import difflib
import logging
import shutil
import numpy as np
import pypdfium2 as pdfium
import typer
from itertools import zip_longest
from pathlib import Path
from typing import List, Optional
from typing_extensions import Annotated

from checks.report import Report
from utils.python.funcoes import log

VOLUMES = ['volume1', 'volume2']
ESCALA = 200 / 72

app = typer.Typer()

logger = logging.getLogger(__spec__.name)


def compara_tex(report):
    """Linhas diferentes entre os .tex, ignorando espaços."""
    antes = Path(report.tex_snapshot).read_text(encoding='utf-8').splitlines()
    agora = Path(report.tex).read_text(encoding='utf-8').splitlines()
    comparacao = difflib.SequenceMatcher(
        None,
        [''.join(linha.split()) for linha in antes],
        [''.join(linha.split()) for linha in agora],
    )
    saida = []
    for bloco in comparacao.get_grouped_opcodes(3):
        saida.append(f'@@ linha {bloco[0][1] + 1} (antes) / {bloco[0][3] + 1} (agora) @@')
        for tipo, i1, i2, j1, j2 in bloco:
            if tipo == 'equal':
                saida += [f'  {linha}' for linha in antes[i1:i2]]
            else:
                saida += [f'- {linha}' for linha in antes[i1:i2]]
                saida += [f'+ {linha}' for linha in agora[j1:j2]]
    return saida


def textos(pdf):
    """Texto de cada página, sem o número da página."""
    paginas = []
    for indice, pagina in enumerate(pdf):
        linhas = pagina.get_textpage().get_text_range().splitlines()
        if linhas and linhas[-1] == pdf.get_page_label(indice):
            linhas.pop()
        paginas.append('\n'.join(linhas))
    return paginas


def renderiza_pagina(pdf, indice):
    """Imagem da página em tons de cinza, ou None se a página não existe."""
    if indice is None:
        return None
    return pdf[indice].render(scale=ESCALA, grayscale=True).to_numpy()


def compara_pdf(report):
    """Páginas diferentes entre os .pdf, sobrepondo as duas versões."""
    antes = pdfium.PdfDocument(report.pdf_snapshot)
    agora = pdfium.PdfDocument(report.pdf)
    documento = pdfium.PdfDocument.new()
    if len(antes) != len(agora):
        logger.info(f'{report.name}: {len(antes)} páginas antes, {len(agora)} agora.')
    comparacao = difflib.SequenceMatcher(
        None,
        textos(antes),
        textos(agora),
        autojunk=False,
    )
    for tipo, i1, i2, j1, j2 in comparacao.get_opcodes():
        if tipo == 'equal' and i1 != j1:
            continue
        for indice_antes, indice_agora in zip_longest(range(i1, i2), range(j1, j2)):
            imagem_antes = renderiza_pagina(antes, indice_antes)
            imagem_agora = renderiza_pagina(agora, indice_agora)
            if imagem_antes is None:
                imagem_antes = np.full_like(imagem_agora, 255)
            if imagem_agora is None:
                imagem_agora = np.full_like(imagem_antes, 255)
            if np.array_equal(imagem_antes, imagem_agora):
                continue

            altura, largura = imagem_agora.shape
            rgb = np.stack([imagem_antes, imagem_agora, imagem_agora], axis=2)
            rgb[(imagem_antes != imagem_agora).any(axis=1), :6] = (255, 0, 0)
            bitmap = pdfium.PdfBitmap.new_native(largura, altura, pdfium.raw.FPDFBitmap_BGR)
            buffer = np.frombuffer(bitmap.buffer, dtype=np.uint8).reshape(altura, bitmap.stride)
            buffer[:, :largura * 3] = rgb[:, :, ::-1].reshape(altura, -1)
            if indice_agora is None:
                documento.import_pages(antes, [indice_antes])
            else:
                documento.import_pages(agora, [indice_agora])
            pagina = documento[len(documento) - 1]
            imagem = pdfium.PdfImage.new(documento)
            imagem.set_bitmap(bitmap)
            imagem.set_matrix(pdfium.PdfMatrix().scale(*pagina.get_size()))
            pagina.insert_obj(imagem)
            pagina.gen_content()
    if len(documento):
        documento.save(report.diff_pdf)
    return len(documento) > 0


@app.callback()
def callback():
    """
    Utilitários para testar a geração dos relatórios.
    """


@app.command()
def diff(volumes: Annotated[Optional[List[str]], typer.Argument()] = None):
    """
    Diferença dos arquivos .tex e .pdf (salvos em checks/diff/).
    """
    shutil.rmtree('checks/diff', ignore_errors=True)
    Path('checks/diff').mkdir()
    diferente = False
    with log('checks'):
        for report in [Report(nome) for nome in volumes or VOLUMES]:
            logger.info(f'Comparando {report.name} com checks/assets/')
            tex = compara_tex(report)
            pdf = compara_pdf(report)
            if not tex and not pdf:
                logger.info(f'{report.name}: sem diferenças')
                continue
            diferente = True
            if tex:
                linhas = [f'--- {report.tex_snapshot}', f'+++ {report.tex}', *tex]
                Path(report.diff).write_text('\n'.join(linhas) + '\n', encoding='utf-8')
                logger.info(f'Verificar {report.diff}')
            if pdf:
                logger.info(f'Verificar {report.diff_pdf}')
    raise typer.Exit(code=int(diferente))


@app.command()
def snapshot(volumes: Annotated[Optional[List[str]], typer.Argument()] = None):
    """
    Salva os arquivos .tex e .pdf dos relatórios para o golden test.
    """
    for nome in volumes or VOLUMES:
        Report(nome).snapshot()


if __name__ == "__main__":
    app()

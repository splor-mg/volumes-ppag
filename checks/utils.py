import difflib
import numpy as np
import pypdfium2 as pdfium
import typer
from pathlib import Path
from typing import List, Optional
from typing_extensions import Annotated
from report import Report

VOLUMES = ['volume1', 'volume2']
ESCALA = 200 / 72

app = typer.Typer()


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


def compara_pdf(report):
    """Páginas diferentes entre os .pdf, com as linhas de texto que mudaram."""
    antes = pdfium.PdfDocument(report.pdf_snapshot)
    agora = pdfium.PdfDocument(report.pdf)
    documento = pdfium.PdfDocument.new()
    saida = []
    if len(antes) != len(agora):
        saida.append(f'@@ número de páginas: {len(antes)} antes, {len(agora)} agora @@')
    for indice in range(min(len(antes), len(agora))):
        pagina_antes = antes[indice]
        pagina_agora = agora[indice]
        imagem_antes = pagina_antes.render(scale=ESCALA, grayscale=True).to_numpy()
        imagem_agora = pagina_agora.render(scale=ESCALA, grayscale=True).to_numpy()
        if np.array_equal(imagem_antes, imagem_agora):
            continue

        texto_antes = pagina_antes.get_textpage().get_text_range().splitlines()
        texto_agora = pagina_agora.get_textpage().get_text_range().splitlines()
        texto_antes = [linha.strip() for linha in texto_antes if linha.strip()]
        texto_agora = [linha.strip() for linha in texto_agora if linha.strip()]
        saida.append(f'@@ página {indice + 1} @@')
        saida += [f'- {linha}' for linha in texto_antes if linha not in texto_agora]
        saida += [f'+ {linha}' for linha in texto_agora if linha not in texto_antes]

        altura, largura = imagem_agora.shape
        rgb = np.stack([imagem_antes, imagem_agora, imagem_agora], axis=2)
        rgb[(imagem_antes != imagem_agora).any(axis=1), :6] = (255, 0, 0)
        bitmap = pdfium.PdfBitmap.new_native(largura, altura, pdfium.raw.FPDFBitmap_BGR)
        buffer = np.frombuffer(bitmap.buffer, dtype=np.uint8).reshape(altura, bitmap.stride)
        buffer[:, :largura * 3] = rgb[:, :, ::-1].reshape(altura, -1)
        documento.import_pages(agora, [indice])
        pagina = documento[len(documento) - 1]
        imagem = pdfium.PdfImage.new(documento)
        imagem.set_bitmap(bitmap)
        imagem.set_matrix(pdfium.PdfMatrix().scale(*pagina.get_size()))
        pagina.insert_obj(imagem)
        pagina.gen_content()
    if len(documento):
        documento.save(report.diff_pdf)
    return saida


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
    Path('checks/diff').mkdir(exist_ok=True)
    diferente = False
    for report in [Report(nome) for nome in volumes or VOLUMES]:
        print(f'-- Comparando {report.name} com checks/assets/ ...')
        Path(report.diff).unlink(missing_ok=True)
        Path(report.diff_pdf).unlink(missing_ok=True)
        tex = compara_tex(report)
        pdf = compara_pdf(report)
        if not tex and not pdf:
            print(f'-- {report.name}: sem diferenças')
            continue
        diferente = True
        linhas = []
        if tex:
            linhas += [f'--- {report.tex_snapshot}', f'+++ {report.tex}', *tex]
        if pdf:
            linhas += [f'--- {report.pdf_snapshot}', f'+++ {report.pdf}', *pdf]
        Path(report.diff).write_text('\n'.join(linhas) + '\n', encoding='utf-8')
        print(f'!- Verificar {report.diff} e {report.diff_pdf} ...')
    raise typer.Exit(code=int(diferente))


@app.command()
def snapshot(volumes: Annotated[Optional[List[str]], typer.Argument()] = None):
    """
    Salva os arquivos tex e pdf dos relatórios para o golden test.
    """
    for nome in volumes or VOLUMES:
        Report(nome).snapshot()


if __name__ == "__main__":
    app()

from dataclasses import dataclass
import shutil


@dataclass
class Report:
    name: str

    @property
    def tex(self):
        return f'{self.name}/pdf/aux_files/{self.name}.tex'

    @property
    def tex_snapshot(self):
        return f'checks/assets/tex/{self.name}.tex'

    @property
    def pdf(self):
        return f'pdf/{self.name}.pdf'

    @property
    def pdf_snapshot(self):
        return f'checks/assets/pdf/{self.name}.pdf'

    @property
    def diff(self):
        return f'checks/diff/{self.name}.diff'

    @property
    def diff_pdf(self):
        return f'checks/diff/{self.name}.pdf'

    def snapshot(self):
        shutil.copy(self.tex, self.tex_snapshot)
        shutil.copy(self.pdf, self.pdf_snapshot)

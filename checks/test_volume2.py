from .report import Report

def test_volume2():
    report = Report('2.volume_geral')
    assert report.test_tex()
    assert report.test_pdf()

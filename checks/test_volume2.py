from .report import Report

def test_volume2():
    report = Report('2.volume_geral', 'volume2')
    assert report.test_tex()
    assert report.test_pdf()

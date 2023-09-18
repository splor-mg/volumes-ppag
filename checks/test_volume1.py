from .report import Report

def test_volume1():
    report = Report('3.volume3', 'volume1')
    assert report.test_tex()
    assert report.test_pdf()

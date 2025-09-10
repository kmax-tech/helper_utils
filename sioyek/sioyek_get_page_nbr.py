
from dataclasses import dataclass
import pymupdf

@dataclass
class DocumentPos:
    page: int
    offset_x: float
    offset_y: float

# is used to get page out of used annotations

#based on https://github.com/ahrm/sioyek-python-extensions/blob/main/src/sioyek/sioyek.py#L677

class Document:

    def __init__(self, path):
        self.path = path
        self.doc = pymupdf.open(self.path)
        self.set_page_dimensions()
        self.cached_hash = None

    def set_page_dimensions(self):
        self.page_heights = []
        self.page_widths = []
        self.cum_page_heights = []

        cum_height = 0
        for i in range(self.doc.page_count):
            page = self.doc.load_page(i)
            # can't simply use the page's mediabox because some documents have non-zero origin
            # see https://github.com/ahrm/sioyek-python-extensions/issues/2#issuecomment-1578255778 
            # width, height = page.mediabox_size
            cropbox = page.cropbox
            width = cropbox[2] - cropbox[0]
            height = cropbox[3] - cropbox[1]

            self.page_heights.append(height)
            self.page_widths.append(width)
            self.cum_page_heights.append(cum_height)
            cum_height += height


    def absolute_to_document_y(self, offset_y):
        page = 0
        while offset_y > self.page_heights[page]:
            offset_y -= self.page_heights[page]
            page += 1
        return (page, offset_y)


    def to_document(self, absolute_document_pos, pypdf=False):
        page, offset_y = self.absolute_to_document_y(absolute_document_pos.offset_y)
        if pypdf:
            return DocumentPos(page, absolute_document_pos.offset_x + self.page_widths[page] / 2, offset_y)
        else:
            return DocumentPos(page, absolute_document_pos.offset_x, offset_y)

if  __name__ == "__main__":
    path = "/Users/max/cvsrepo/research-in-progress/tira/ECIR-25/ecir25-dataset-search-benchmark-paper-final/ecir25-dr-benchmark-frame.pdf"
    Document(path)
.pragma library

.import "catalog/ShapeCatalog.js" as ShapeCatalog

function catalog() {
    return ShapeCatalog.all();
}

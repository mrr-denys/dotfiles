import QtQuick

// Guards hover-selection against synthetic pointer events: a list rebuild
// recreates delegates under the resting cursor, and Qt then reports a
// position change even though the user never moved the mouse. Ignore hover
// for a short window after each reset; real moves afterwards still select.
QtObject {
  property Item referenceItem: null
  property double armedAt: 0

  function reset() { armedAt = Date.now() + 200 }

  function moved(item, mouse) {
    return Date.now() >= armedAt
  }
}

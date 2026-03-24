class UUIDReproProcessor extends AudioWorkletProcessor {
  constructor() {
    super();

    try {
      const readCString = (ptr) => {
        let text = "";
        while (HEAPU8[ptr] !== 0) {
          text += String.fromCharCode(HEAPU8[ptr]);
          ptr += 1;
        }
        return text;
      };

      const uuids = Array.from({ length: 5 }, () => readCString(_generate_uuid()));
      const uniqueCount = new Set(uuids).size;

      this.port.postMessage({
        ok: true,
        uuids,
        uniqueCount,
        allSame: uniqueCount === 1,
        note: uniqueCount === 1
          ? "uuid_generate() returned the same UUID on every call"
          : "uuid_generate() produced multiple UUIDs",
      });
    } catch (error) {
      this.port.postMessage({
        ok: false,
        name: error && error.name ? error.name : "Error",
        message: error && error.message ? error.message : String(error),
        stack: error && error.stack ? error.stack : "",
      });
      console.error("UUID repro failed:", error);
    }
  }

  process() {
    return true;
  }
}

registerProcessor("uuid-repro", UUIDReproProcessor);

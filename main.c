#include <emscripten/emscripten.h>
#include <uuid/uuid.h>

EMSCRIPTEN_KEEPALIVE
const char* generate_uuid(void) {
  static char uuid_str[37];
  uuid_t uuid;
  uuid_generate(uuid);
  uuid_unparse(uuid, uuid_str);
  return uuid_str;
}

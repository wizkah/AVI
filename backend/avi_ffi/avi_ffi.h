/* C-Schnittstelle des AVI-Kerns. Zeichenketten sind UTF-8-JSON und gehören dem Aufrufer
 * (mit avi_string_free freigeben). */
#pragma once
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct AviSimulation AviSimulation;

char *avi_designs_json(void);
/* NULL, wenn die Bauweise unbekannt ist. `unix_ms` ist die aktuelle Zeit (für die echte Mondphase). */
AviSimulation *avi_simulation_start(const char *design_id, uint64_t seed, uint64_t unix_ms);
/* Kurs laut Systemkompass (0 = Nord, 90 = Ost) und Standort in Grad; was das Gerät nicht weiß, ist NaN. */
char *avi_simulation_step(AviSimulation *simulation, uint32_t dt_ms, double tuned_hz, double device_heading_deg,
                          double latitude, double longitude);
void avi_simulation_free(AviSimulation *simulation);
void avi_string_free(char *text);

/* Nur Desktop: HTTPS-Server, der die PWA ins lokale Netz liefert. */
typedef struct AviServer AviServer;
/* NULL, wenn der Start scheitert; dann steht in `error` der Grund (mit avi_string_free freigeben). */
AviServer *avi_server_start(const char *web_dir, const char *data_dir, char **error);
/* {"appUrl", "certificateUrl", "fingerprint", "appQr": {"size", "bits"}, "certificateQr": {...}} */
char *avi_server_info_json(const AviServer *server);
void avi_server_stop(AviServer *server);

#ifdef __cplusplus
}
#endif

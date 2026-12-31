/// A living mob spoke: (mob/living/speaker, list/listening, message_raw, message_language, list/spans, list/message_mods, message_range)
#define COMSIG_GLOB_LIVING_SPEECH "!living_speech"

/// Sent to the radio a line came from once the line is delivered: (datum/signal/subspace/vocal/signal, message, list/radios)
#define COMSIG_RADIO_LINE_DELIVERED "radio_line_delivered"

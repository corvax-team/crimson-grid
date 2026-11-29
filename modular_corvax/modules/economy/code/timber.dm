/// Stumps would stay forever where trees were felled; the forest is meant to be cut down for good
/obj/structure/flora/tree/stump/Initialize(mapload)
	. = ..()
	if(!mapload)
		return INITIALIZE_HINT_QDEL

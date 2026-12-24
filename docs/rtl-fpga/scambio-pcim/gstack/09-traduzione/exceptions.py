# read by compare.py. Each of these was looked at: the two meanings are different things in the source, or the two names live in different scopes.
_X, _S = 'scambio-pcim/', 'exchange-shell/'
SPLIT = {
    (_X + 'banco/memoria.h', 'letto'): {'head', 'was_read'},                   # the head of the ring; in the probe of the registers, "it was read"
    (_X + 'banco/banco.cpp', 'can'): {'channels', 'channel'},                  # the list of the channels; the channel of a lot
    (_X + 'banco/banco.cpp', 'a'): {'a', 'to'}, (_X + 'banco/vera.cpp', 'a'): {'a', 'to'},      # "to", the destination; everywhere else the size of the ring or an address
    # in our methods that replace those of core-v4 the arguments keep their names; in our own ones they are translated
    (_X + 'banco/vera.py', 'ingressi'): {'ingressi', 'inputs'}, (_X + 'banco/vera.py', 'maschera'): {'maschera', 'mask'}, (_X + 'banco/vera.py', 'reattivo'): {'reattivo', 'reactive'},
    (_X + 'banco/vera.py', 'Macchina'): {'Macchina', 'Machine'},               # the class of core-v4 and ours
    (_X + 'banco/vera.py', 'macchina'): {'macchina', 'machine'},               # prove4.macchina and ours
}
MERGE = {
    (_S + 'host/exchange_platform.c', 'wait_us'): {'aspetta_us', 'wait_us'},   # a member of fnxs_platform, and the function already there that is put in it
    (_S + 'tests/host_test.c', 'read'): {'leggi', 'read'},                     # a member, and read() of the system
    (_X + 'banco/dirette.h', 'read'): {'leggi', 'read'},                       # after patches.py: a method, and a local of case 25
    (_X + 'banco/vera.cpp', 'error'): {'errore', 'error'},                     # after patches.py: the member of fnxs_host, and that of xs_machine
    (_X + 'banco/vera.cpp', 'write'): {'scrivi', 'write'},                     # after patches.py: a method, and an argument of ocl()
    (_X + 'prove.py', 'path'): {'da', 'path'}, (_X + 'prove.py', 'run'): {'esegui', 'run'}, (_X + 'prove.py', 'groups'): {'gruppi', 'groups'},      # os.path, subprocess.run, Match.groups
    (_S + 'tests/cores.py', 'library'): {'libreria', 'library'},               # real_cores.library = library
}
# one old name with different new names in different files
ACROSS = {
    'a': {'a', 'to'}, 'can': {'channels', 'channel'},
    'an': {'ring', 'rings'}, 'cadenza': {'cadence', 'repeat_timer'}, 'camp': {'bell', 'bell_address'}, 'ing': {'inp', 'inputs'}, 'letto': {'head', 'was_read'}, 'parte': {'participant', 'departure'},
    'prima': {'before', 'first', 'earliest'}, 'riga': {'line', 'row'}, 'vuole': {'wants', 'expect'},
}
TEXT_SPLIT = {(_X + 'prove.py', 'risultati'): {'risultati', 'results'}}        # the folder of phase 3a and lr10, and ours

"""The names of the exchange, before and after. ALL is for every C, C++ and SystemVerilog file; FILE adds to it, or replaces it, in one file; ONCE gives another name
to the uses on the lines that contain a text. A name that is in no table stays as it is: the ports of the v4 core (tx_*, rx_*, cr_*, cred_*, h_*, o_stato...) are not here on purpose."""


def pairs(text):
    out = {}
    for x in text.split():
        a, b = x.split('=')
        assert a not in out, a
        out[a] = b
    return out


FILES = pairs('''LEGGIMI.md=README.md banco/banco.cpp=bench/bench.cpp banco/dirette.h=bench/direct.h banco/durata.h=bench/duration.h banco/memoria.h=bench/memory.h
banco/vera.cpp=bench/real_cores.cpp banco/vera.py=bench/real_cores.py banco/vera_top.sv=bench/real_cores_top.sv costruisci.sh=build.sh guasti.py=faults.py prove.py=all_tests.py
stima_yosys.sh=yosys_area.sh rtl/fnxs_scambio.sv=rtl/fnxs_exchange.sv rtl/fnxs_manda.sv=rtl/fnxs_send.sv rtl/fnxs_ricevi.sv=rtl/fnxs_receive.sv rtl/genera_crc.py=rtl/make_crc.py
rtl/fnxs_crc.svh=rtl/fnxs_crc.svh host/fnxs_host.h=host/fnxs_host.h .gitignore=.gitignore
risultati/prove.txt=results/tests.txt risultati/durata.txt=results/duration.txt risultati/guasti.txt=results/faults.txt risultati/stima-yosys.txt=results/yosys-area.txt''')

HOST = pairs('''fnxs_accendi=fnxs_turn_on fnxs_spegni=fnxs_turn_off fnxs_manda=fnxs_send fnxs_ricevi=fnxs_receive fnxs_rendi=fnxs_give_back fnxs_credito=fnxs_take_credit fnxs_gira=fnxs_flush
fnxs_niente=fnxs_idle fnxs_guarda=fnxs_look fnxs_suona=fnxs_ring_bell fnxs_stato=fnxs_status fnxs_avanti=fnxs_advance fnxs_posto=fnxs_place fnxs_zona=fnxs_zone_bytes fnxs_anello_byte=fnxs_ring_bytes
fnxs_off_anello=fnxs_ring_offset fnxs_off_camp=fnxs_bell_offset fnxs_piattaforma=fnxs_platform fnxs_lotto=fnxs_lot fnxs_scambio=fnxs_exchange
FNXS_SEGNO=FNXS_MAGIC FNXS_IDENTITA=FNXS_IDENTITY FNXS_MAX_RIGHE=FNXS_MAX_LINES FNXS_CODA_CREDITI=FNXS_CREDIT_QUEUE FNXS_ACCESO=FNXS_ON FNXS_FERMO=FNXS_STOPPED FNXS_NIENTE=FNXS_IDLE
FNXS_R_VERSIONE=FNXS_R_VERSION FNXS_R_COMANDO=FNXS_R_COMMAND FNXS_R_STATO=FNXS_R_STATUS FNXS_R_ERRORI=FNXS_R_ERRORS FNXS_R_NUMERO=FNXS_R_NUMBER FNXS_R_SESSIONE=FNXS_R_SESSION
FNXS_R_CADENZA=FNXS_R_CADENCE FNXS_R_CAMP=FNXS_R_BELL FNXS_R_CONTA=FNXS_R_COUNTERS FNXS_R_PARTE=FNXS_R_PARTICIPANT
tutte=all vir=virt fis=phys leggi=read scrivi=write aspetta_us=wait_us sessione=session''')

ALL = dict(HOST, **pairs('''avuti=got_back bene=good c_e=present dati=data detto=told errore=error legge=reader scrive=writer letto=head letto_da=head_to lotto=lot corsa=run male=bad mandati=sent messaggi=messages
nuovo=newer vecchio=older posto=place rendi=give_back resto=rest righe=lines riga=line riletture=rereads scritta=peer_tail usati=used giro=ring_size coda=tail cadenza=cadence
CONFERME=MAX_WRITES acceso=on accendi=turn_on spegni=turn_off fermo=stopped niente=idle attivo=active attivo_r=active_r quieto=quiet quieto_m=quiet_m quieto_r=quiet_r errori=errors anello=ring anello_a=ring_a
attesa=credit_wait camp=bell camp_mio=my_bell an_scrivo=ring_write an_leggo=ring_read conta=counters eventi_e=events_e eventi_n=events_n sempre=always_ok no=refused
tx_mio=tx_self cr_mio=cr_self cr_locale=cr_local m_tx_pronto=m_tx_ready m_cr_pronto=m_cr_ready m_niente=m_idle l_posto=l_room l_prende=l_takes
mio_v=self_v mio_lotto=self_lot mio_corsa=self_run mio_k=self_k mio_riga=self_line mio_ultima=self_last mio_d=self_d
letto_mio=head_from coda_da=tail_to o_pronto=o_ready o_lotto=o_lot o_corsa=o_run o_riga=o_line o_ultima=o_last rc_lotto=rc_lot rx_libero=rx_free inutili=unused scambio=exchange manda=sender ricevi=receiver
macchina=machine e_spento=e_off e_lotto=e_lot e_camp=e_bell e_fermo=e_stuck n_messaggio=n_message n_riga=n_line n_soli=n_credits_only n_campanello=n_bell n_pieno=n_full n_rilettura=n_reread
azzera=clear parte=participant nell_anello=in_ring a_giro=round_robin da=from i_mio=i_self i_ultima=i_last i_riga=i_line i_lotto=i_lot i_corsa=i_run c0_noto=c0_known dentro=midway butta=discard
l_riga=l_line l_lotto=l_lot l_corsa=l_run i_noto=i_known i_giusta=i_right i_buona=i_good occupate=used_lines lotti=lots
y1_prima=y1_first y2_prima=y2_first y1_fine=y1_end y2_fine=y2_end y3_fine=y3_end crc_pezzi=crc_pieces crc_unisci=crc_join crc_avanti=crc_advance crc_campo=crc_field
cr_eta=cr_age cr_scaduto=cr_expired cr_c=cr_any cr_tutti=cr_all prendi=take c0_via=c0_goes c0_scrive=c0_writes
P_SCEGLI=P_CHOOSE P_CONTA=P_COUNT P_DECIDI=P_DECIDE P_FAI=P_DO p_stato_t=p_state_t turno=turn t_dati=t_data giro_cr=rr_credits t_usati=t_used t_righe=t_lines t_corsa=t_run t_lotto=t_lot testa=front
m_posto=m_room t_pieno=t_full senza_posto=no_room E_SCEGLI=E_CHOOSE E_CAMP=E_BELL E_RIGHE=E_LINES e_stato_t=e_state_t suona=to_ring ripeti=again coda_detta=tail_told letto_detto=head_told
giro_rip=rr_again giro_s=rr_bell cerca=search letto_tanto=head_behind e_resto=e_rest e_prima=e_first e_soli=e_credits_only in_volo=outstanding emetti_ok=issue_ok da_suonare=bells_due
g_camp=g_bell g_prima=g_first g_resto=g_rest s_camp=s_bell s_prima=s_first s_ultima=s_last scorre=moves g_ultima=g_last g_riga=g_line
r1_sg=r1_poll NSG=NPOLL occupato=busy t_arr=t_arrived t_fatte=t_done riga_v=line_v r1_da=r1_from ria_m=summary_m sg_occ=poll_busy sg_n=poll_n sg_conta=poll_count sg_ora=poll_now sg_id=poll_id
sg_arriva=poll_arrives sg_via=poll_goes chi=who io=self giro_a=ring_size C_SCEGLI=C_CHOOSE C_APRI=C_OPEN C_TRATTO=C_SPAN C_EMETTI=C_ISSUE c_stato_t=c_state_t ep_att=ep_now vuole=wants giro_c=rr_read
c_resto=c_rest liberi=free_places tocca_ri=line_turn ri_puo=line_can ri_via=line_goes libera_v=free_v libera_t=free_t q_resto=q_rest q_ultima=q_last k_ultima=k_last k_resto=k_rest
brutto=spoiled verifica=verify v_ultima=v_last m_resto=m_rest cf_posto=cf_room v_buono=v_good k_vecchio=k_old k_testa_no=k_header_bad avanti=moves_on cade=falls orologio=timer da_quanto=how_long rilegge=rereading
d_testa=d_header d_resto=d_rest x_testa=x_header h_lotto=h_lot h_corsa=h_run h_riga=h_line x_ferma=x_stalled d_legge=d_reads
vera_top=real_cores_top Vvera_top=Vreal_cores_top Vfnxs_scambio=Vfnxs_exchange
Anello=Ring Battuta=Beat Canale=Channel Caso=Rng Corsa=Run Cruda=Raw Diretta=Direct Esito=Outcome Giro=Lap Lettura=Read Lotto=Lot Macchina=Machine Memoria=Memory Modulo=Module Porta=Port Raffica=Burst
Scritta=Write Tempi=Timing applica=apply arrivato=arrived arrivo=arrival aspetta=wait att=w attesa_credito=credit_delay attesa_min=credit_delay_min attesi=expected avanza=advance aw_aspetta_w=aw_waits_w
aw_chiuso=aw_shut w_chiuso=w_shut banda_r=rate_r banda_w=rate_w basta=enough buchi=gaps bugia=lie buoni=accepted cad=every cam=bell camp_coda=bell_tail camp_letto=bell_head campanello=bell_at
campanello_host=host_bell campiona=sample campo=field can=channels canali=max_channels caso=rng che=what ciclo=cycle cicli=cycles conf_a_caso=random_conf conf_durata=duration_conf controlla_fine=check_end
copie=copies corri=run_all corsa_a_caso=random_run cr_ora=cr_now credibile=credible crediti=credits crediti_host=host_credits crediti_ok=credits_ok credito=credit cruda=raw crude=raws crudi_cr=raw_credits
da_ultima=since_last dati_aw=aw_given dato=data_beat diretta=direct disponi=layout durata=duration fai_lotto=make_lot fam=family fatte=done fatto=done ferma_fino=stalled_until fine=end finito=finished
foto=snapshot fra=between gettoni_r=tokens_r gettoni_w=tokens_w gira=go giri=laps guarda=watch guasta_r=spoil_r guasta_w=spoil_w guida=drive host_ogni=host_every host_pausa=host_pause host_prossimo=host_next
id_ora=id_now in_arrivo=arriving in_ordine=in_order ind=addr ing=inp ing_prima=inp_before ingresso=input inizio=start latenza=latency lenta=slow let=head_now lettore=reader_of letture=reads
lotti_ok=lots_ok male_s=bad_s manda_crude=send_raw max_volo=max_reads mescola=mix mess=msgs misurati=measured moto=motion niente_da=idle_since nuovi_canali=new_channels opz=options passi=steps passo=step
peggio=worst perche=why pezzi=pieces prima=before prima_rx=first_rx prima_tx=first_tx primo=first_error pronta=ready_at pronto=ready riavvii=restarts ricomincia=start_over righe_a_host=lines_to_host
righe_da_host=lines_from_host righe_ok=lines_ok righe_per_fpga=lines_per_fpga righe_r=lines_r righe_w=lines_w ril=rr rilegge_ok=reread_ok rimasti=left ritardo_credito=credit_latency rompi=breaks rotta=broken
rotte=broken_n rovina=late rx_ferma=rx_stall rx_lunga=rx_stall_max scegli_canale=choose_channel scritte=written seme=seed sguardi=polls soli=only solo_questi=only_these stato=status stessa=to_self su=chance
testata=header tolto=removed tot_mess=tot_msgs tot_righe=tot_lines traffico=traffic tutto=total ultima=last ultima_b=last_b ultima_rx=last_rx ultima_tx=last_tx ultima_vista=last_seen ultimo_moto=last_motion
un_giro=one_lap uno=one vista=seen viste_1=seen_1 visti=seen vuota=is_empty w_ferma=w_stalled zona=zone zona_di=zone_of
FERMATA=STOP G_AVVIO=G_START G_ERRORI=G_ERRORS G_FERMI=G_STILL G_MASCHERA=G_MASK Gruppo=Group INGRESSO=INPUT PARTENZE=DEPARTURES STATO=STATE USCITA=OUTPUT Vera=RealCores anche_moduli=modules_too
avute=received avvio=start_at c_cicli=c_cycles c_lotti=c_lots c_ril=c_rereads corsa_n=run_n da_j=from_j da_sola=alone ferma=stops gr=groups limite=limit loc_da=loc_from mas=mask meta=partway modo=mode modo_=mode_
n_usc=n_out numero=number nuovo_host_dopo=new_host_after ogni=every prepara=prepare prossimo=next_k prova=attempt quante=how_many quante_uscite=outputs_of senza_rst=no_rst sfalsa=stagger svuota=drain tipo=type
tutti=complete viaggio=travelling voci=entries
v_accendi=v_turn_on v_cade=v_crash v_conto=v_count v_corsa=v_run v_errore=v_error v_leggi=v_read v_leggi_tanti=v_read_many v_libera=v_free v_lotti=v_lots v_nuovo=v_new v_passa=v_pass v_prepara=v_prepare
v_scritture=v_writes v_svuota=v_drain v_uscita=v_output'''))

FILE = {
    'rtl/fnxs_manda.sv': pairs('cadenza=repeat_timer'),
    'banco/memoria.h': pairs('an=rings prima=earliest coda=tail'),
    'banco/banco.cpp': pairs('letto=was_read parte=departure fine=until'),
    'banco/durata.h': pairs('prima=first riga=row parte=departure'),
    'banco/dirette.h': pairs('an=rings vuole=expect camp=bell_address parte=departure'),
    'banco/vera.cpp': pairs('ing=inputs fine=until'),
    'host/fnxs_host.h': pairs('an=ring'),
}
# file -> (text on the line, name) -> new name
ONCE = {'banco/memoria.h': {('bool ingresso, bool letto', 'letto'): 'was_read', ('if (letto && !(st & 1)', 'letto'): 'was_read'}}

# one word for two things, on the same line too: written in the Italian source before the names are changed. `can` is the list of the channels and the channel of a lot; `a` is "to" in two structures
BEFORE = {
    'banco/banco.cpp': [(r'\b([le])\.can\b', r'\1.channel'), (r'(struct Lotto \{ int )can\b', r'\1channel'), (r'(struct Cruda \{ int )a\b', r'\1to'), (r'(v->tx_a = z\.)a\b', r'\1to')],
    'banco/vera.cpp': [(r'(struct Lotto \{ int tipo, da, )a, loc_a\b', r'\1to, loc_to'), (r'\bo\.a\b', 'o.to'), (r'\bo\.loc_a\b', 'o.loc_to'), (r'(lotti\[l\.lotto\]\.)a\b', r'\1to')],
}

# names of the families of tests, and of what is printed
WORDS = pairs('caso=random ordine=reorder lontane=far rxpronto=rxready pieno=full mestesso=self spegni=stop dirette=direct durata=duration')

# exchange-shell is already in English: only what comes from the exchange changes there
SHELL = dict(HOST, **pairs('scambio=exchange Vera=RealCores ciclo=cycle passo=step acceso=on fermo=stopped niente=idle'))

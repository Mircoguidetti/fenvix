// Banco UVM di PicoRV32 per G0 (PIANO-v4, fase 5). Stesso comportamento di fase1/banco/banco_pico.py:
// memoria da 64 KiB col firmware a 0, risposta al ciclo dopo, 0x10000000 stampa un carattere, 0x10000004 chiude la
// prova; resetn = 0 per i primi 8 cicli. Il banco interviene a ogni ciclo (caso peggiore del piano per la velocità).
// Forma UVM classica: agente con driver reattivo e monitor, transazione per ogni accesso, porta di analisi,
// scoreboard. Il monitor calcola anche un'impronta (FNV-1a a 64 bit) dei bit delle uscite che il banco usa per
// rispondere (come banco_pico.usate), ciclo per ciclo, per confrontare chip in Verilator e chip dietro il guscio;
// mem_instr va nella transazione ma non nell'impronta (lo controlla traccia.sh).
package pico_pkg;
  import uvm_pkg::*;
`ifndef uvm_component_utils
  `include "uvm_macros.svh"
`endif

  localparam int RESET = 8;
  localparam int LIMITE = 1000000;                                 // come --cicli di prova_pico_cpp.py
  localparam logic [31:0] USCITA = 32'h1000_0000;
  localparam logic [31:0] FINE   = 32'h1000_0004;

  class pico_item extends uvm_sequence_item;
    `uvm_object_utils(pico_item)
    int unsigned ciclo;
    bit [31:0] addr, wdata, rdata;
    bit [3:0]  wstrb;
    bit        instr;
    function new(string name = "pico_item");
      super.new(name);
    endfunction
  endclass

  // memoria condivisa fra driver e monitor (il driver la usa per rispondere, il monitor solo per i conti)
  class pico_mem extends uvm_object;
    `uvm_object_utils(pico_mem)
    bit [7:0] m[65536];
    function new(string name = "pico_mem");
      super.new(name);
    endfunction
    function void carica(string file);
      bit [31:0] w[16384];
      $readmemh(file, w);
      foreach (w[i]) for (int b = 0; b < 4; b++) m[4*i+b] = w[i][8*b +: 8];
    endfunction
  endclass

  class pico_driver extends uvm_driver #(pico_item);
    `uvm_component_utils(pico_driver)
    virtual pico_if vif;
    pico_mem mem;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(virtual pico_if)::get(this, "", "vif", vif)) `uvm_fatal("NO_VIF", "manca vif")
      if (!uvm_config_db#(pico_mem)::get(this, "", "mem", mem)) `uvm_fatal("NO_MEM", "manca mem")
    endfunction
    virtual task run_phase(uvm_phase phase);
      int unsigned k = 0;
      bit pronto = 0;
      bit [31:0] dato = 0, a;
      vif.resetn = 0; vif.mem_ready = 0; vif.mem_rdata = 0;          // ingressi del ciclo 0
      forever begin
        @(vif.cb);                                                   // fronte k: uscite del ciclo k
        if (k >= RESET) begin
          if (pronto) pronto = 0;
          else if (vif.cb.mem_valid) begin
            a = vif.cb.mem_addr;
            if (vif.cb.mem_wstrb != 0) begin
              if (a + 4 <= 65536) for (int b = 0; b < 4; b++) if (vif.cb.mem_wstrb[b]) mem.m[a+b] = vif.cb.mem_wdata[8*b +: 8];
              dato = 0;
            end else dato = (a + 4 <= 65536) ? {mem.m[a+3], mem.m[a+2], mem.m[a+1], mem.m[a]} : 0;
            pronto = 1;
          end
        end
        k++;
        vif.cb.resetn    <= (k >= RESET);                            // ingressi del ciclo k+1
        vif.cb.mem_ready <= pronto;
        vif.cb.mem_rdata <= dato;
      end
    endtask
  endclass

  class pico_monitor extends uvm_monitor;
    `uvm_component_utils(pico_monitor)
    virtual pico_if vif;
    uvm_analysis_port #(pico_item) ap;
    longint unsigned impronta = 64'hcbf29ce484222325;
    int unsigned cicli = 0;
    function new(string name, uvm_component parent);
      super.new(name, parent);
      ap = new("ap", this);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(virtual pico_if)::get(this, "", "vif", vif)) `uvm_fatal("NO_VIF", "manca vif")
    endfunction
    function void mescola(bit [31:0] x);
      for (int b = 0; b < 4; b++) begin
        impronta ^= x[8*b +: 8];
        impronta *= 64'h100000001b3;
      end
    endfunction
    virtual task run_phase(uvm_phase phase);
      int unsigned k = 0;
      bit pronto = 0;
      bit [31:0] mask;
      pico_item t;
      phase.raise_objection(this);
      forever begin
        @(vif.cb);
        if (k >= LIMITE) begin                                         // il firmware non è finito: prova fallita
          `uvm_error("G0", $sformatf("nessun trap in %0d cicli", LIMITE))
          phase.drop_objection(this);
          break;
        end
        if (k >= RESET) begin
          mescola({30'b0, vif.cb.trap, vif.cb.mem_valid});              // bit usati dal banco (banco_pico.usate)
          if (vif.cb.trap) begin
            cicli = k + 1;
            phase.drop_objection(this);
            break;
          end
          if (pronto) pronto = 0;
          else if (vif.cb.mem_valid) begin
            mask = 0;
            for (int b = 0; b < 4; b++) if (vif.cb.mem_wstrb[b]) mask[8*b +: 8] = 8'hff;
            mescola(vif.cb.mem_addr); mescola({28'b0, vif.cb.mem_wstrb}); mescola(vif.cb.mem_wdata & mask);
            t = pico_item::type_id::create("t");
            t.ciclo = k; t.addr = vif.cb.mem_addr; t.wstrb = vif.cb.mem_wstrb; t.wdata = vif.cb.mem_wdata & mask;
            t.instr = vif.cb.mem_instr;
            ap.write(t);
            pronto = 1;
          end
        end
        k++;
      end
    endtask
  endclass

  class pico_agent extends uvm_agent;
    `uvm_component_utils(pico_agent)
    pico_driver drv;
    pico_monitor mon;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      drv = pico_driver::type_id::create("drv", this);
      mon = pico_monitor::type_id::create("mon", this);
    endfunction
  endclass

  class pico_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(pico_scoreboard)
    uvm_analysis_imp #(pico_item, pico_scoreboard) imp;
    string testo = "";
    bit [31:0] fine = 0;
    bit c_e_fine = 0;
    int unsigned accessi = 0, scritture = 0;
    function new(string name, uvm_component parent);
      super.new(name, parent);
      imp = new("imp", this);
    endfunction
    function void write(pico_item t);
      accessi++;
      if (t.wstrb != 0) begin
        scritture++;
        if (t.addr == USCITA) testo = {testo, string'(t.wdata[7:0])};
        else if (t.addr == FINE) begin fine = t.wdata; c_e_fine = 1; end
      end
    endfunction
  endclass

  class pico_env extends uvm_env;
    `uvm_component_utils(pico_env)
    pico_agent agt;
    pico_scoreboard sb;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      agt = pico_agent::type_id::create("agt", this);
      sb = pico_scoreboard::type_id::create("sb", this);
    endfunction
    function void connect_phase(uvm_phase phase);
      agt.mon.ap.connect(sb.imp);
    endfunction
  endclass

  class pico_test extends uvm_test;
    `uvm_component_utils(pico_test)
    pico_env env;
    pico_mem mem;
    // valori attesi: fase 1 (fase2/modello/prova_pico_cpp.py, ATTESO)
    string atteso_testo = "ok\n";
    bit [31:0] atteso_fine = 32'd3331305460;
    int unsigned atteso_cicli = 621533;
    // impronta del chip in Verilator (rtl-base, rtl-uvm17, rtl-uvm20, 21/12/2026): un guscio che sbaglia anche un
    // solo bit usato dal banco per rispondere (non mem_instr), in un solo ciclo, la cambia (revisione gstack giro 1, rilievo 1)
    longint unsigned atteso_impronta = 64'h68aff4b0567ced7e;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      string fw;
      super.build_phase(phase);
      mem = pico_mem::type_id::create("mem");
      if (!$value$plusargs("FIRMWARE=%s", fw)) `uvm_fatal("NO_FW", "manca +FIRMWARE=file.hex")
      mem.carica(fw);
      uvm_config_db#(pico_mem)::set(this, "*", "mem", mem);
      env = pico_env::type_id::create("env", this);
    endfunction
    function void report_phase(uvm_phase phase);
      `uvm_info("G0", $sformatf("cicli %0d, accessi %0d, scritture %0d, testo %p, fine %0d, impronta %016h",
                env.agt.mon.cicli, env.sb.accessi, env.sb.scritture, env.sb.testo, env.sb.fine, env.agt.mon.impronta), UVM_NONE)
      if (env.sb.testo != atteso_testo) `uvm_error("G0", $sformatf("testo %p, atteso %p", env.sb.testo, atteso_testo))
      if (!env.sb.c_e_fine || env.sb.fine != atteso_fine) `uvm_error("G0", $sformatf("fine %0d, atteso %0d", env.sb.fine, atteso_fine))
      if (env.agt.mon.cicli != atteso_cicli) `uvm_error("G0", $sformatf("cicli %0d, attesi %0d", env.agt.mon.cicli, atteso_cicli))
      if (env.agt.mon.impronta != atteso_impronta)
        `uvm_error("G0", $sformatf("impronta %016h, attesa %016h", env.agt.mon.impronta, atteso_impronta))
    endfunction
  endclass
endpackage

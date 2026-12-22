// Banco UVM con N agenti per il chip `multi` (N copie indipendenti di PicoRV32, agenti/multi.py). Usa le classi del
// banco di G0 così come sono (pico_pkg.sv: item, memoria, driver, monitor, agente, scoreboard): cambiano solo
// l'ambiente, che ne crea N, e il test, che controlla ogni agente come il test di G0 controlla il suo.
// N viene da +define+N_AGENTI=N (lo stesso N del chip e di tb_uvm_N.sv). Ogni agente ha la sua memoria (copia del
// firmware) e il suo scoreboard; la sua interfaccia arriva da tb_uvm_N.sv con il percorso uvm_test_top.env.agt<i>.
package multi_pkg;
  import uvm_pkg::*;
  import pico_pkg::*;
`ifndef uvm_component_utils
  `include "uvm_macros.svh"
`endif

  localparam int N = `N_AGENTI;

  class multi_env extends uvm_env;
    `uvm_component_utils(multi_env)
    pico_agent agt[N];
    pico_scoreboard sb[N];
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      for (int i = 0; i < N; i++) begin
        agt[i] = pico_agent::type_id::create($sformatf("agt%0d", i), this);
        sb[i] = pico_scoreboard::type_id::create($sformatf("sb%0d", i), this);
      end
    endfunction
    function void connect_phase(uvm_phase phase);
      for (int i = 0; i < N; i++) agt[i].mon.ap.connect(sb[i].imp);
    endfunction
  endclass

  class multi_test extends uvm_test;
    `uvm_component_utils(multi_test)
    multi_env env;
    pico_mem mem[N];
    // valori attesi per ogni copia: gli stessi del test di G0 (pico_pkg.sv, pico_test)
    string atteso_testo = "ok\n";
    bit [31:0] atteso_fine = 32'd3331305460;
    int unsigned atteso_cicli = 621533;
    longint unsigned atteso_impronta = 64'h68aff4b0567ced7e;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      string fw;
      super.build_phase(phase);
      if (!$value$plusargs("FIRMWARE=%s", fw)) `uvm_fatal("NO_FW", "manca +FIRMWARE=file.hex")
      for (int i = 0; i < N; i++) begin
        mem[i] = pico_mem::type_id::create($sformatf("mem%0d", i));
        mem[i].carica(fw);
        uvm_config_db#(pico_mem)::set(this, $sformatf("env.agt%0d.*", i), "mem", mem[i]);
      end
      env = multi_env::type_id::create("env", this);
    endfunction
    function void report_phase(uvm_phase phase);
      longint unsigned tutte = 64'hcbf29ce484222325;
      for (int i = 0; i < N; i++) begin
        pico_monitor m = env.agt[i].mon;
        pico_scoreboard s = env.sb[i];
        `uvm_info("AGENTI", $sformatf("agente %0d: cicli %0d, accessi %0d, scritture %0d, testo %p, fine %0d, impronta %016h",
                  i, m.cicli, s.accessi, s.scritture, s.testo, s.fine, m.impronta), UVM_NONE)
        if (s.testo != atteso_testo) `uvm_error("AGENTI", $sformatf("agente %0d: testo %p", i, s.testo))
        if (!s.c_e_fine || s.fine != atteso_fine) `uvm_error("AGENTI", $sformatf("agente %0d: fine %0d", i, s.fine))
        if (m.cicli != atteso_cicli) `uvm_error("AGENTI", $sformatf("agente %0d: cicli %0d", i, m.cicli))
        if (m.impronta != atteso_impronta) `uvm_error("AGENTI", $sformatf("agente %0d: impronta %016h", i, m.impronta))
        for (int b = 0; b < 8; b++) begin tutte ^= m.impronta[8*b +: 8]; tutte *= 64'h100000001b3; end
      end
      // riga che leggono misura.sh e analisi: cicli dell'agente 0 e impronta delle N impronte in fila
      `uvm_info("G0", $sformatf("agenti %0d, cicli %0d, impronta %016h", N, env.agt[0].mon.cicli, tutte), UVM_NONE)
    endfunction
  endclass
endpackage

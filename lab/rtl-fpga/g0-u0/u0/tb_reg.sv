// U0: cima dell'esempio Antmicro (verilator-uvm-example, commit e2c9b49, tb.sv) con un chip in mezzo. Unica
// differenza con l'originale: due istanze dell'interfaccia (ingresso e uscita del chip), reg_dut fra le due, e il
// monitor di ogni agente sulla sua interfaccia; driver, monitor, sequenza e scoreboard dell'esempio sono presi così come sono.
module tbench_top;
  import uvm_pkg::*;
  import sig_pkg::*;

  bit clk;
  bit reset;

  always #5 clk = ~clk;

  initial begin
    reset = 1;
    #12 reset = 0;
  end

  sig_if intf_drv (clk, reset);
  sig_if intf_mon (clk, reset);
  reg_dut dut (.clk(clk), .reset(reset), .sig_in(intf_drv.sig), .sig_out(intf_mon.sig));

  initial begin
    // l'esempio dà a tutti la stessa interfaccia ("*"); qui il monitor dell'agente d guarda l'ingresso del chip e
    // quello dell'agente m l'uscita, così lo scoreboard confronta davvero ingresso e uscita
    uvm_config_db#(virtual sig_if.DRIVER)::set(uvm_root::get(), "*", "vif", intf_drv.DRIVER);
    uvm_config_db#(virtual sig_if.MONITOR)::set(uvm_root::get(), "uvm_test_top.env.sig_agnt_d.*", "vif", intf_drv.MONITOR);
    uvm_config_db#(virtual sig_if.MONITOR)::set(uvm_root::get(), "uvm_test_top.env.sig_agnt_m.*", "vif", intf_mon.MONITOR);
  end

  initial begin
    run_test();
  end
endmodule

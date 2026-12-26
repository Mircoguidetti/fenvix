// One core of circuit.py alone: the host writes registers, table and program, then one Vcycle runs. Every write of the pipeline comes out with its cycle.
module core_bench;
  parameter int L = 5, HOST = 700, CYCLES = 400;
  logic clk = 0;
  logic [91:0] host [0:HOST-1];                            // {space, offset, word of 72 bits}
  logic prep = 0, ready = 0, on = 0, av = 0, last = 0, h_v = 0, out = 0;
  logic [1:0] h_sp; logic [17:0] h_off; logic [71:0] h_wd;
  logic t_wep, e_vuota; logic [10:0] t_wap; logic [16:0] t_wdp;
  fnx4_core #(.L(L), .W(64)) dut (.clk(clk), .prep_inizio(prep), .prep_fine(ready), .attivo(on), .av(av), .fine(last), .j0(1'b1), .rnd(9'd0), .h_v(h_v), .h_we(h_v),
    .h_sp(h_sp), .h_off(h_off), .h_wd(h_wd), .h_rd(), .inj_v(), .inj_dst(), .inj_rd(), .inj_val(), .arr_v(1'b0), .arr_rd(8'd0), .arr_val(16'd0), .x_testa(),
    .x_togli(1'b0), .cw_v(1'b0), .cw_a(12'd0), .cw_d(16'd0), .t_wep(t_wep), .t_wen(), .t_mwe(), .t_xwe(), .t_wap(t_wap), .t_wan(), .t_wdp(t_wdp), .t_wdn(),
    .t_mwa(), .t_mwd(), .t_xval(), .e_vuota(e_vuota), .e_piena(), .e_secca());
  integer f;
  task tick; begin #1 clk = 1; #1 clk = 0; end endtask
  initial begin
    $readmemh("host.hex", host);
    f = $fopen("writes.txt", "w");
    for (int i = 0; i < HOST; i++) begin h_v = 1; {h_sp, h_off, h_wd} = host[i]; tick; end
    h_v = 0; on = 1; prep = 1; tick; prep = 0;
    repeat (12) tick;
    ready = 1; tick; ready = 0; av = 1;
    for (int t = 0; t < CYCLES; t++) begin
      last = t == CYCLES - 1;
      #0.1;
      if (t_wep) $fwrite(f, "%0d %0d %0d\n", t, t_wap, t_wdp);
      if (e_vuota) $fwrite(f, "empty at %0d\n", t);
      tick;
    end
    $fclose(f);
    $finish;
  end
endmodule

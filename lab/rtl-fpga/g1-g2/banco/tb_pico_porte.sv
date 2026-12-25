// Banco di G1 per PicoRV32: copia di g0-u0/uvm-pico/tb_traccia.sv (banco della traccia di G0, che controlla firmware,
// cicli e impronta e calcola `tutto` sulle 6 uscite di G0) con in più l'impronta `altre` sulle 7 uscite che il guscio
// generato riproduce e quello a mano di G0 no: pcpi_valid, pcpi_rs1, pcpi_rs2, trace_valid, trace_data, pcpi_insn, eoi
// (con il convertitore di oggi 4 registri e 3 costanti nel FNX-IR, pcpi_insn, eoi e trace_data; fino al giro 3 erano 5 e
// 2), a ogni ciclo, reset compreso. G3: `logic` is the same on the 5 outputs that are logic after the registers and an
// input (mem_la_*), read before each edge, after the inputs change and at half cycle, and `changes` counts their changes. Il chip simulato da Verilator e il chip dietro il guscio generato devono dare le stesse impronte.
module tb;
  localparam int RESET = 8;
  localparam logic [31:0] USCITA = 32'h1000_0000;
  localparam logic [31:0] FINE   = 32'h1000_0004;
  bit clk;
  always #5 clk = ~clk;
  logic resetn = 0, mem_ready = 0;
  logic [31:0] mem_rdata = 0;
  wire trap, mem_valid, mem_instr;
  wire [31:0] mem_addr, mem_wdata;
  wire [3:0] mem_wstrb;
  wire        mem_la_read, mem_la_write, pcpi_valid, trace_valid;
  wire [31:0] mem_la_addr, mem_la_wdata, pcpi_insn, pcpi_rs1, pcpi_rs2, eoi;
  wire [3:0]  mem_la_wstrb;
  wire [35:0] trace_data;
  picorv32 dut (
    .clk(clk), .resetn(resetn), .trap(trap),
    .mem_valid(mem_valid), .mem_instr(mem_instr), .mem_ready(mem_ready),
    .mem_addr(mem_addr), .mem_wdata(mem_wdata), .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata),
    .mem_la_read(mem_la_read), .mem_la_write(mem_la_write), .mem_la_addr(mem_la_addr),
    .mem_la_wdata(mem_la_wdata), .mem_la_wstrb(mem_la_wstrb),
    .pcpi_valid(pcpi_valid), .pcpi_insn(pcpi_insn), .pcpi_rs1(pcpi_rs1), .pcpi_rs2(pcpi_rs2),
    .pcpi_wr(1'b0), .pcpi_rd(32'b0), .pcpi_wait(1'b0), .pcpi_ready(1'b0),
    .irq(32'b0), .eoi(eoi), .trace_valid(trace_valid), .trace_data(trace_data));

  bit [7:0] m[65536];
  bit [31:0] w[16384];
  string fw, testo = "";
  bit [31:0] fine = 0, a, mask;
  bit pronto = 0;
  int unsigned k = 0, accessi = 0, scritture = 0;
  longint unsigned impronta = 64'hcbf29ce484222325;
  longint unsigned tutto = 64'hcbf29ce484222325;
  longint unsigned altre = 64'hcbf29ce484222325;
  longint unsigned la = 64'hcbf29ce484222325, changes = 0;
  function automatic void mix_la();
    la = (la ^ {58'b0, mem_la_read, mem_la_write, mem_la_wstrb}) * 64'h100000001b3;
    la = (la ^ {32'b0, mem_la_addr}) * 64'h100000001b3;
    la = (la ^ {32'b0, mem_la_wdata}) * 64'h100000001b3;
  endfunction
  always @(posedge clk) begin mix_la(); #2 mix_la(); end
  always @(negedge clk) mix_la();
  always @(mem_la_read or mem_la_write or mem_la_addr or mem_la_wdata or mem_la_wstrb) changes++;
  function automatic void mescola(bit [31:0] x);
    for (int b = 0; b < 4; b++) begin impronta ^= x[8*b +: 8]; impronta *= 64'h100000001b3; end
  endfunction
  initial begin
    if (!$value$plusargs("FIRMWARE=%s", fw)) $fatal(1, "manca +FIRMWARE");
    $readmemh(fw, w);
    foreach (w[i]) for (int b = 0; b < 4; b++) m[4*i+b] = w[i][8*b +: 8];
  end
  // al fronte k: uscite del ciclo k (prese prima del fronte, come il clocking block del banco UVM con input #1)
  always @(posedge clk) begin : banco
    bit v, t;
    bit [31:0] ad, wd;
    bit [3:0] ws;
    v = mem_valid; t = trap; ad = mem_addr; wd = mem_wdata; ws = mem_wstrb;
    tutto ^= {5'b0, t, v, mem_instr}; tutto *= 64'h100000001b3;
    tutto ^= {60'b0, ws}; tutto *= 64'h100000001b3;
    for (int b = 0; b < 4; b++) begin tutto ^= ad[8*b +: 8]; tutto *= 64'h100000001b3; end
    for (int b = 0; b < 4; b++) begin tutto ^= wd[8*b +: 8]; tutto *= 64'h100000001b3; end
    altre ^= {62'b0, pcpi_valid, trace_valid}; altre *= 64'h100000001b3;
    for (int b = 0; b < 4; b++) begin altre ^= pcpi_rs1[8*b +: 8]; altre *= 64'h100000001b3; end
    for (int b = 0; b < 4; b++) begin altre ^= pcpi_rs2[8*b +: 8]; altre *= 64'h100000001b3; end
    for (int b = 0; b < 5; b++) begin altre ^= 64'(trace_data >> (8*b)) & 64'hff; altre *= 64'h100000001b3; end
    for (int b = 0; b < 4; b++) begin altre ^= pcpi_insn[8*b +: 8]; altre *= 64'h100000001b3; end
    for (int b = 0; b < 4; b++) begin altre ^= eoi[8*b +: 8]; altre *= 64'h100000001b3; end
    if (k >= 1000000) $fatal(1, "G0 base: ERRORE: nessun trap in 1000000 cicli");
    if (k >= RESET) begin
      mescola({30'b0, t, v});
      if (t) begin
        $display("G0 base: cicli %0d, accessi %0d, scritture %0d, testo %p, fine %0d, impronta %016h",
                 k + 1, accessi, scritture, testo, fine, impronta);
        // valori attesi: fase 1; impronta del chip in Verilator (come pico_pkg.sv). Con un errore esce con 1
        if (testo != "ok\n" || fine != 32'd3331305460 || k + 1 != 621533 || impronta != 64'h68aff4b0567ced7e)
          $fatal(1, "G0 base: ERRORE");
        $display("G0 base: OK");
        $display("G0 traccia: tutto %016h", tutto);
        $display("G1 traccia: altre %016h", altre);
        $display("G3: logic %016h changes %016h", la, changes);
        $finish;
      end
      if (pronto) pronto = 0;
      else if (v) begin
        mask = 0;
        for (int b = 0; b < 4; b++) if (ws[b]) mask[8*b +: 8] = 8'hff;
        mescola(ad); mescola({28'b0, ws}); mescola(wd & mask);
        accessi++;
        if (ws != 0) begin
          scritture++;
          if (ad == USCITA) testo = {testo, string'(wd[7:0])};
          else if (ad == FINE) fine = wd;
          else if (ad + 4 <= 65536) for (int b = 0; b < 4; b++) if (ws[b]) m[ad+b] = wd[8*b +: 8];
          mem_rdata <= #1 0;
        end else mem_rdata <= #1 (ad + 4 <= 65536) ? {m[ad+3], m[ad+2], m[ad+1], m[ad]} : 0;
        pronto = 1;
      end
    end
    k++;
    resetn <= #1 (k >= RESET);
    mem_ready <= #1 pronto;
  end
endmodule

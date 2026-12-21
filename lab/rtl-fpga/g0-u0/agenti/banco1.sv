// Banco semplice senza UVM per una copia di PicoRV32 dentro `multi`: la stessa logica di uvm-pico/tb_base.sv
// (memoria, tempi, impronta), messa in un modulo con le porte di una copia. tb_base_N.sv ne mette uno per copia e
// chiude la prova quando tutte le copie hanno finito.
module banco1 (
  input clk,
  output logic resetn, mem_ready,
  output logic [31:0] mem_rdata,
  input trap, mem_valid,
  input [31:0] mem_addr, mem_wdata,
  input [3:0] mem_wstrb,
  output bit finito, ok,
  output int unsigned cicli,
  output longint unsigned impronta
);
  localparam int RESET = 8;
  localparam logic [31:0] USCITA = 32'h1000_0000;
  localparam logic [31:0] FINE   = 32'h1000_0004;
  bit [7:0] m[65536];
  bit [31:0] w[16384];
  string fw, testo = "";
  bit [31:0] fine = 0, a, mask;
  bit pronto = 0;
  int unsigned k = 0, accessi = 0, scritture = 0;
  function automatic void mescola(bit [31:0] x);
    for (int b = 0; b < 4; b++) begin impronta ^= x[8*b +: 8]; impronta *= 64'h100000001b3; end
  endfunction
  initial begin
    resetn = 0; mem_ready = 0; mem_rdata = 0; finito = 0; ok = 0; cicli = 0; impronta = 64'hcbf29ce484222325;
    if (!$value$plusargs("FIRMWARE=%s", fw)) $fatal(1, "manca +FIRMWARE");
    $readmemh(fw, w);
    foreach (w[i]) for (int b = 0; b < 4; b++) m[4*i+b] = w[i][8*b +: 8];
  end
  always @(posedge clk) if (!finito) begin : banco
    bit v, t;
    bit [31:0] ad, wd;
    bit [3:0] ws;
    v = mem_valid; t = trap; ad = mem_addr; wd = mem_wdata; ws = mem_wstrb;
    if (k >= 1000000) $fatal(1, "G0 base: ERRORE: nessun trap in 1000000 cicli");
    if (k >= RESET) begin
      mescola({30'b0, t, v});
      if (t) begin
        $display("G0 base %m: cicli %0d, accessi %0d, scritture %0d, testo %p, fine %0d, impronta %016h",
                 k + 1, accessi, scritture, testo, fine, impronta);
        ok = (testo == "ok\n" && fine == 32'd3331305460 && k + 1 == 621533 && impronta == 64'h68aff4b0567ced7e);
        cicli = k + 1;
        finito = 1;
      end else if (pronto) pronto = 0;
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

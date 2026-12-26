// A number made from every port of FnxTop (clock excepted), just before each rising edge and in the middle of each cycle.
// It is bound to the chip and to the wrapper alike; the bench does not see it. Two runs with the same lines had the same values.
//   FP n hash    after n cycles, every 1000 and at the end; the last line also counts the requests and answers taken
//   +FPLIST=file one line per cycle: number, hash of that cycle alone before the edge, and in the middle: to find the first difference
module fingerprint (
`include "fp_ports.svh"
);
`include "fp_bits.svh"
  localparam int WORDS = (BITS + 63) / 64;
  wire [64*WORDS-1:0] padded = (64*WORDS)'(all);
  longint unsigned hash = 64'hcbf29ce484222325, middle = 0;
  longint unsigned cycles = 0, mem_a = 0, mem_d = 0, mmio_a = 0, mmio_d = 0, core_a = 0;
  int list = 0;
  string file;
  initial if ($value$plusargs("FPLIST=%s", file)) list = $fopen(file, "w");
  function automatic longint unsigned mix(longint unsigned h, logic [64*WORDS-1:0] x);
    for (int i = 0; i < WORDS; i++) begin
      h = (h ^ x[64*i +: 64]) * 64'h9e3779b97f4a7c15;
      h ^= h >> 29;
    end
    return h;
  endfunction
  always @(negedge clock) begin
    hash = mix(hash, padded);
    if (list != 0) middle = mix(1, padded);
  end
  always @(posedge clock) begin
    hash = mix(hash, padded);
    if (list != 0) $fdisplay(list, "%0d %016x %016x", cycles, mix(1, padded), middle);
    cycles++;
    if (!reset) begin
      if (mem_tl_0_a_valid & mem_tl_0_a_ready) mem_a++;
      if (mem_tl_0_d_valid & mem_tl_0_d_ready) mem_d++;
      if (mmio_tl_0_a_valid & mmio_tl_0_a_ready) mmio_a++;
      if (mmio_tl_0_d_valid & mmio_tl_0_d_ready) mmio_d++;
      if (tile0_tl[434] & tile0_tl[433]) core_a++;
    end
    if (cycles % 1000 == 0) $display("FP %0d %016x", cycles, hash);
  end
  final $display("FP end %0d %016x taken: mem %0d requests %0d answers, mmio %0d requests %0d answers, core 0 %0d requests",
                 cycles, hash, mem_a, mem_d, mmio_a, mmio_d, core_a);
endmodule
bind FnxTop fingerprint fnx_fp (.*);

// Records what the chip and the bench put on the ports, one row for each clock edge, as seen just before the edge.
//   +RECORD=FILE  rows read back by the replay of gen_replay.py      +STIMLOG=PREFIX  a_ready of both buses, in PREFIX.ready
module pk_record;
  import bench_types::*;
  localparam int OUT = 240 + `NTILES * $bits(tile_tl_t), IN = 160;
  import "DPI-C" function int  rp_record_open(string file, int out_bits, int in_bits);
  import "DPI-C" function void rp_record(input bit [OUT-1:0] o, input bit [IN-1:0] i);
  import "DPI-C" function void rp_record_close();
  wire [OUT-1:0] o;
  wire [IN-1:0]  i;
  assign o[239:0] = {tb.mmio_d_ready, tb.mmio_a_corrupt, tb.mmio_a_data, tb.mmio_a_mask, tb.mmio_a_address, tb.mmio_a_source, tb.mmio_a_size, tb.mmio_a_param, tb.mmio_a_opcode, tb.mmio_a_valid,
                     tb.mem_d_ready,  tb.mem_a_corrupt,  tb.mem_a_data,  tb.mem_a_mask,  tb.mem_a_address,  tb.mem_a_source,  tb.mem_a_size,  tb.mem_a_param,  tb.mem_a_opcode,  tb.mem_a_valid};
  for (genvar k = 0; k < `NTILES; k++) assign o[240 + k * $bits(tile_tl_t) +: $bits(tile_tl_t)] = tb.tile_tl[k];
  assign i = 160'({tb.mem_d_data, tb.mmio_d_source, tb.mmio_d_size, tb.mmio_d_opcode, tb.mmio_d_valid, tb.mmio_a_ready,
                   tb.mem_d_source, tb.mem_d_size, tb.mem_d_opcode, tb.mem_d_valid, tb.mem_a_ready, tb.reset});
  bit    recording = 0, stimuli = 0;
  int    f, n = 0;
  bit [63:0] r0 = 0, r1 = 0;
  initial begin
    string name;
    if ($value$plusargs("RECORD=%s", name)) recording = rp_record_open(name, OUT, IN) != 0;
    if ($value$plusargs("STIMLOG=%s", name)) begin stimuli = 1; f = $fopen({name, ".ready"}, "w"); end
  end
  always @(posedge tb.clock) begin
    if (recording) rp_record(o, i);
    if (stimuli) begin
      r0[n % 64] = tb.mem_a_ready; r1[n % 64] = tb.mmio_a_ready; n++;
      if (n % 64 == 0) begin $fdisplay(f, "R 0 %h\nR 1 %h", r0, r1); r0 = 0; r1 = 0; end
    end
  end
  final begin
    if (recording) rp_record_close();
    if (stimuli) begin $fdisplay(f, "R 0 %h\nR 1 %h", r0, r1); $fclose(f); end
  end
endmodule
bind tb pk_record record ();

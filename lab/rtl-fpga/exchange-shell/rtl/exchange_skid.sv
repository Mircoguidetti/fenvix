// Two-place register slice for one valid/ready channel. Every output, `s_ready` included, comes straight from a register, so no
// combinational path crosses the slice in either direction. One beat per cycle, one cycle of latency, order kept. `s_ready` is high
// out of reset and stays high as long as `m_ready` does (the exchange never lowers RREADY and BREADY).
//
// AWS puts a Xilinx axi_register_slice between a PCIM master and the shell (cl_pcim_mstr.sv). That IP is not available outside
// Vivado; this module does the same job, and what is simulated is what gets synthesized.
module exchange_skid #(
  parameter int W = 8
) (
  input  logic         clk, rst,
  input  logic         s_valid, output logic s_ready, input  logic [W-1:0] s_data,
  output logic         m_valid, input  logic m_ready, output logic [W-1:0] m_data
);
  logic         spare_v;                       // the second place: used only when a beat arrives while the output is stuck
  logic [W-1:0] spare;
  wire          leaves = !m_valid || m_ready;  // the output place is free at the next edge
  wire          enters = s_valid && s_ready;
  always_ff @(posedge clk) begin
    if (rst) begin
      m_valid <= 1'b0; spare_v <= 1'b0; s_ready <= 1'b1;
    end else if (leaves) begin                 // the spare beat, if any, is the older one
      m_valid <= spare_v || enters; spare_v <= 1'b0; s_ready <= 1'b1;
    end else if (enters) begin
      spare_v <= 1'b1; s_ready <= 1'b0;
    end else s_ready <= !spare_v;
    if (leaves) m_data <= spare_v ? spare : s_data;
    if (enters) spare <= s_data;
  end
endmodule

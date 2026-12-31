module t #(parameter int DEPTH = 8, W = 16) (input logic clk, rst_n, input logic wr_valid, input logic [W-1:0] wr_data, output logic wr_ready, output logic rd_valid, output logic [W-1:0] rd_data, input logic rd_ready, output logic [$clog2(DEPTH):0] level, output logic almost_full);
  localparam int AW = $clog2(DEPTH);
  logic [W-1:0] mem [DEPTH]; logic [AW:0] wp, rp;
  wire push = wr_valid & wr_ready, pop = rd_valid & rd_ready;
  assign level = wp - rp; assign wr_ready = level != DEPTH; assign rd_valid = |level; assign almost_full = level >= DEPTH - 2;
  assign rd_data = mem[rp[AW-1:0]];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {wp, rp} <= '0; else begin wp <= wp + (AW+1)'(push); rp <= rp + (AW+1)'(pop); end
  always_ff @(posedge clk) if (push) mem[wp[AW-1:0]] <= wr_data;
endmodule

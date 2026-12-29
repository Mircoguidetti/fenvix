module t(input logic clk, rst_n, input logic fill, clean, input logic [7:0] fa, ca, ra, output logic dq, input logic [7:0][15:0] x, output logic [15:0] mx);
  logic [255:0] dirty;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) dirty <= '0; else begin if (fill) dirty[fa] <= 1'b1; if (clean) dirty[ca] <= 1'b0; end
  always_ff @(posedge clk) dq <= dirty[ra];
  logic [14:0][15:0] v; assign v[7:0] = x; assign mx = v[14];
  for (genvar i=0;i<7;i++) assign v[8+i] = v[2*i] > v[2*i+1] ? v[2*i] : v[2*i+1];
endmodule

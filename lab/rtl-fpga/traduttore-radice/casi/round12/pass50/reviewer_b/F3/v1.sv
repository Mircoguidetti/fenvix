// two pages of 24 bytes, position made of a base and an offset of 6 bits each, looked at before the write
module v1(input logic clk, input logic pg, input logic [5:0] base, off, input logic [7:0] d, input logic we, output logic [191:0] q);
  logic [23:0][7:0] m [2]; int p; assign p = base + off;
  always_ff @(posedge clk) begin if (we && p < 24) m[pg][p] <= d; q <= m[~pg]; end
endmodule

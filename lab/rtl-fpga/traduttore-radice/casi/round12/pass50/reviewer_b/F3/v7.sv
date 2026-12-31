module v7(input logic clk, input logic [7:0] base, input logic [2:0] off, input logic [7:0] d, input logic we, output logic [7:0] y);
  logic [7:0] m [40]; int p; assign p = base + off; always_ff @(posedge clk) begin if (we && p < 40) m[p] <= d; y <= m[base[4:0]]; end
endmodule

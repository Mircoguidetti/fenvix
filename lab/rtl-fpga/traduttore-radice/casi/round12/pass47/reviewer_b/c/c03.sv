module c03(input logic clk, input logic [15:0] a, output logic [7:0] y, output logic [7:0] z);
  logic [15:0] cnt; wire hit = cnt == 16'hBEE5;
  always @(hit or clk) y = 8'h55;
  always_ff @(posedge clk) begin z <= y; cnt <= cnt + a; end
endmodule

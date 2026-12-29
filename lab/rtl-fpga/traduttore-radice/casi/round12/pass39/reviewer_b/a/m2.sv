module t(input logic clk, input logic [7:0] a, input logic en, input logic [1:0] s, output logic [7:0] y);
 logic [3:0][7:0] w;
 always_latch if (!clk) w[0] = a;
 always_ff @(posedge clk) begin w[1] <= w[0]; w[2][3:0] <= w[1][7:4]; w[3] <= w[2]; end
 assign w[2][7:4] = w[1][3:0] ^ a[3:0];
 assign y = w[s];
endmodule

module t(input logic clk, rst, input logic [7:0] a, input logic en, input logic [1:0] s, output logic [7:0] y);
 logic [0:39] w;
 assign w[0:7] = a;
 always_ff @(posedge clk) begin w[8:39] <= w[0:31]; if (en) w[8 + 8*s +: 8] <= w[s*8 +: 8]; end
 assign y = w[8*s +: 8];
endmodule

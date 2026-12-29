module t(input logic clk, input logic [7:0] a, input logic en, input logic [1:0] s, output logic [7:0] y, output logic [7:0] w [0:3]);
 always_comb begin w[0] = a; if (en) w[0] = w[3] + 1; end
 always_ff @(posedge clk) begin w[1] <= w[0]; w[2] <= w[1]; w[3] <= w[2]; if (s==1) w[3] <= w[0]; end
 assign y = w[s];
endmodule

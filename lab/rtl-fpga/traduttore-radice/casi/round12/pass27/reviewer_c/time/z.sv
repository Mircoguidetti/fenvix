module top(input clk, input w, input [9:0] s, output logic [31:0] y); logic [31:0] t [1024] = '{default: '0}; always_ff @(posedge clk) begin y <= t[s]; if (w) t[s] <= y + 1; end endmodule

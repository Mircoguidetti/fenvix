module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule








module z9(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk) begin case (a) inside [1:5], 9: o <= 1; 8'b1???_0000: o <= 2; default o <= o + 1; endcase end endmodule












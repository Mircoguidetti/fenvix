module d21_cast_mix(input clk, input signed [3:0] a, input [7:0] b, output reg [15:0] q, r); always @(posedge clk) begin q <= signed'(b) + a; r <= int'(b) - 6'(a) + unsigned'(a) * shortint'(signed'(b[3:0])); end
endmodule

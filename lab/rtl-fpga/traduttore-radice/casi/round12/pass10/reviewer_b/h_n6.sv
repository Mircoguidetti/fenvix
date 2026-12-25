module n6(input clk, input [7:0] a, b, input [2:0] s, output logic [7:0] y, z, w, output [7:0] v);
 always_ff @(posedge clk) begin y <= a / a; z <= (a ^ b) / (a ^ b); w <= a[s +: 1] / a[s +: 1]; end assign v = b / b;
endmodule

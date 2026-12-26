//C clk=2
module r1(input clk, input signed [99:0] a0, input [128:0] a1, input v3, output [7:0] ov10);
 logic [7:0] v10; always_comb begin v10 = (v3 / 6'd8); if ((a0[0+(8'(a0) % 80) +: 21] >>> 20)) v10 = (-(&{1'b1, (a0[85:19] / 67'd29)} ^ (a0[85:19] / 67'd29))); v10[7:4] += 48'(a1[0+(8'(a0) % 43) +: 87]); end
 assign ov10 = v10;
endmodule

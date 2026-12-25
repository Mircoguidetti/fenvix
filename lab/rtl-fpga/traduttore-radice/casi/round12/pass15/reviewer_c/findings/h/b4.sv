module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] m [16]; always_comb begin for (int i = 0; i < 16; i++) m[i] = a; m[b[4:0]] = 0; end assign o = m[b[19:16]]; assign o2 = 0;
endmodule

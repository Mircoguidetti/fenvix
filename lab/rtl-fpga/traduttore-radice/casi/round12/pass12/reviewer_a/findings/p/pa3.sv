module pa3(input clk, input [2047:0] in, input [79:0] sel, input [15:0] en, output logic [2047:0] out);
 always_ff @(posedge clk) for (int o=0;o<16;o++) if (en[o]) out[o*128+:128] <= in[sel[o*5+:4]*128+:128]; else out[o*128+:128] <= out[o*128+:128] ^ in[o*128+:128];
endmodule

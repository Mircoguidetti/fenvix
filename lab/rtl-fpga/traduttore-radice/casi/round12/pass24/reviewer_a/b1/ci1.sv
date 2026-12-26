module ci1(input clk, input bit [3:0] x, q, output reg y, output reg z, output logic w);
always_comb case (x) inside q: y = 0; default: y = 1; endcase
always_comb if (x ==? q) z = 0; else z = 1;
always_ff @(posedge clk) case (x) inside q: w <= 0; default: w <= 1; endcase
endmodule

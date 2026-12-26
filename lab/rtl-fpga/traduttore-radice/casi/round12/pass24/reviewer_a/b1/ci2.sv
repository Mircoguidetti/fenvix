module ci2(input clk, input bit [3:0] x, q, output reg y, output reg z, output logic w);
always_comb case (x) inside q, 4'd3: y = 0; default: y = 1; endcase
always_comb begin case (x) inside q: ; default: z = 1; endcase z=1; if (x==5) z=0; end
always_ff @(posedge clk) case (1'b1) x ==? q: w <= 0; default: w <= 1; endcase
endmodule

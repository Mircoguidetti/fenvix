module cj2(input clk, input bit [3:0] x, q, output logic e1, e2,e3,e4,e5);
logic y1,y2,y3,y4,y5; 
always_comb unique case (x) inside q: y1 = 0; default: y1 = 1; endcase
assign e1 = y1 ^ (x!=q);
always_comb begin y2 = 1; if (x ==? q) y2 = 0; end  assign e2 = y2 ^ (x!=q);
always_comb begin y3 = (x ==? q) ? 0 : 1; end  assign e3 = y3 ^ (x!=q);
always_comb begin y4 = 1; if (x ==? q) ; else y4=0; end  assign e4 = y4 ^ (x==q);
always_comb begin if (x ==? q) begin y5 = 0; end else if (x == 4) y5 = 1; else y5 = 1; end  assign e5 = y5 ^ (x!=q);
endmodule

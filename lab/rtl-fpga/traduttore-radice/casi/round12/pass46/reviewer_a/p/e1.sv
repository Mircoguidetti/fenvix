module e1(input clk, input st, input [2:0] ae, input [69:0] d, output logic [69:0] o);
 logic [69:0] t [8]; logic [69:0] c;
 always_ff @(posedge clk) begin t[ae] <= d; if (st) c = d; else c = t[c[2:0]]; o <= c; end
endmodule

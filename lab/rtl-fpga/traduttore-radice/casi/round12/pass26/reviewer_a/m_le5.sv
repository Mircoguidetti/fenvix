package p; let en(x) = |x; endpackage
module sb(input en, input [3:0] d, output [3:0] q); assign q = en ? d : 0; endmodule
module le5(input clk, input en, input [3:0] d, output logic [3:0] q, output [3:0] z); import p::*; sb u(.en(en), .d, .q(z)); always_ff @(posedge clk) case (en) 1'b1: q <= d; default: q <= {4{en}}; endcase endmodule

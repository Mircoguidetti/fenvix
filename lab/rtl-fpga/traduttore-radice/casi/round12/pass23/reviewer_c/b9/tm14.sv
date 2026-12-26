package q14; task automatic t(output logic [7:0] o); o=1; endtask endpackage package r14; task automatic t(output logic [7:0] o); o=2; endtask endpackage
module tm14(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import q14::*; import r14::t; always_comb begin y=0; t(y[7:0]); end assign e=2; endmodule 

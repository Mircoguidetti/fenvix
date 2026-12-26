//C clk=2,cc=6@1
module b9(input clk, input cc, input [7:0] a, output logic [7:0] o);
 logic s; always_ff @(posedge clk) s <= cc;
 always_ff @(posedge clk) o <= $past(cc) ? a : o + s;
endmodule

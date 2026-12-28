module strap #(parameter ID=8'h42)(output logic [7:0] id); assign id=ID; endmodule
module n6(input clk, rst_n, input we, input [7:0] d, output logic [7:0] cfg); logic [7:0] id=8'h00; strap u(.id); initial cfg=id; always_ff @(posedge clk) if(we) cfg<=d; endmodule

module strap #(parameter ID=8'h42)(output logic [7:0] id); assign id=ID; endmodule
module n8(input clk, input we, input [7:0] d, output logic [7:0] cfg, y); logic [7:0] id=8'h00; strap u(.id); initial cfg=8'h10; always_ff @(posedge clk) if(we) cfg<=d^id; assign y=id; endmodule

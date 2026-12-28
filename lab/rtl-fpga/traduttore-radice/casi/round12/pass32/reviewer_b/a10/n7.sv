module strap #(parameter ID=8'h42)(output logic [7:0] id); assign id=ID; endmodule
module n7(input clk, input we, input [7:0] d, output logic [7:0] cfg, y); logic [7:0] id[0:1]='{default:8'h00}; strap u(.id(id[0])); initial cfg=id[0]; always_ff @(posedge clk) if(we) cfg<=d; assign y=id[1]; endmodule

module strap(output logic [7:0] id); always_comb id=8'h42; endmodule
module n10(input clk, input we, input [7:0] d, output logic [7:0] cfg, y); logic [7:0] id=8'h11; strap u(.id); initial cfg=id; always_ff @(posedge clk) if(we) cfg<=d^id; assign y=id; endmodule

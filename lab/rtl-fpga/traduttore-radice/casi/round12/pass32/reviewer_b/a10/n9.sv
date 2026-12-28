module strap(input [7:0] a, output logic [7:0] id); always_comb id=a&8'h0; endmodule
module n9(input clk, input we, input [7:0] d, output logic [7:0] cfg, y); logic [7:0] id=8'h11; strap u(.a(d),.id); initial cfg=id; always_ff @(posedge clk) if(we) cfg<=d^id; assign y=id; endmodule

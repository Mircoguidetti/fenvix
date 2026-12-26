module icg(input clk, input en, input te, output g); logic q; always_latch if(!clk) q = en|te; assign g = clk&q; endmodule
module lat(input clk, input rst_n, input [3:0] we, input [1:0] ra, input [12:0] d, output [12:0] q, output logic [12:0] acc);
 logic [12:0] rf[4]; wire [3:0] gc; genvar i; generate for(i=0;i<4;i=i+1) begin:g icg c(.clk, .en(we[i]), .te(1'b0), .g(gc[i])); always_ff @(posedge gc[i] or negedge rst_n) if(!rst_n) rf[i]<=13'(i*5); else rf[i]<=d ^ 13'(i); end endgenerate
 assign q=rf[ra]; always_ff @(posedge clk or negedge rst_n) if(!rst_n) acc<=0; else acc<=acc+q;
endmodule

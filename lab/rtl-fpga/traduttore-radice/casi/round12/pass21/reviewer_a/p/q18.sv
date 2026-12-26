
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 logic [7:0] x=0,y=0; always_ff @(posedge clk) begin x<=a; if (c) x<=b; end always_ff @(posedge clk) y<=c?b:a; assign g=x; assign h=y;
endmodule

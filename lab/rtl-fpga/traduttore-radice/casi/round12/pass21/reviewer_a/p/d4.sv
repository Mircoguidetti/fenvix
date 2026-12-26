 module m #(parameter logic [15:0] P=0)(input [7:0] a, output [7:0] g); assign g=a+P[15:8]; endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 for (genvar i=0;i<2;i++) begin : L localparam logic [7:0] BASE=8'h80*(i+1)-1; m #(.P(BASE+BASE)) u(a,g[8*i+:8]); end if (1) begin : R localparam logic [15:0] BASE=0; assign g[31:16]=BASE; end assign h={16'd0,8'(a+1),a};
endmodule

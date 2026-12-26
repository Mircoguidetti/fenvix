
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam logic [2:0] W=14; logic [6:0] v; always_comb begin v=0; v[W+:2]=a[1:0]; end assign g=v; assign h={a[0],6'd0};
endmodule

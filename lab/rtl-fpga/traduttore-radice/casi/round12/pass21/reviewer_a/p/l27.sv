
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam logic signed [3:0] S=15; generate case (8'd15) S: assign g=1; default: assign g=0; endcase endgenerate assign h=1;
endmodule

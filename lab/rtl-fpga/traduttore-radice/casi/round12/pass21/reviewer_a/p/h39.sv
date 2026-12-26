
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 always_comb begin g=0; case (a[1:0]) 0,1: g=1; 2: ; default: g=2; endcase end assign h=a[1]?(a[0]?2:0):1;
endmodule

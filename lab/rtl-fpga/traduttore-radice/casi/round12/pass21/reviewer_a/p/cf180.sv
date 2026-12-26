
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 function automatic logic signed [31:0] f(input logic [7:0] x); logic [7:0] t; logic [9:0] u; int n; logic signed [12:0] sg; logic [7:0] m[4]; begin t = x; u = 3; n = 1; sg = -2; m[0]=1; m[1]=x; m[2]=5; m[3]=9; f = 0; if (sg) return (sg * 8'd0); t[n[1:0]] = t; end endfunction wire zz = s[3:0] == a[3:0] && s[3:0] != a[3:0]; localparam logic [63:0] P0 = 64'(f(8'h7)); localparam logic [63:0] P1 = 64'(f(8'hc8)); localparam logic [63:0] P2 = 64'(f(8'h3b)); localparam logic [63:0] P3 = 64'(f(8'hf)); assign g = 32'(P0)*1^32'(P1)*3^32'(P2)*5^32'(P3)*7; assign h = 32'(64'(f(8'h7 | 8'(zz))))*1^32'(64'(f(8'hc8 | 8'(zz))))*3^32'(64'(f(8'h3b | 8'(zz))))*5^32'(64'(f(8'hf | 8'(zz))))*7;
endmodule

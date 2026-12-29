module t(input logic clk, rst, input logic [511:0] x, input logic [5:0] sh, output logic [511:0] y);
 logic [511:0] st [0:6]; logic [5:0] s [0:6]; assign st[0]=x; assign s[0]=sh;
 for (genvar i=0;i<6;i++) always_ff @(posedge clk) begin st[i+1] <= s[i][i] ? {st[i][511-(8<<i):0], st[i][511 -: (8<<i)]} : st[i]; s[i+1]<=s[i]; end
 assign y=st[6]; endmodule
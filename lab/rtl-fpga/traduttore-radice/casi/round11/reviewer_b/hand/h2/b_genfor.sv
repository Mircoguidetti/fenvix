//C clk=2
module b_genfor(input clk, input [7:0] a, b, input cin, output [8:0] s, output reg [7:0] p); wire [8:0] c; assign c[0] = cin; genvar i; for (i = 0; i < 8; i = i + 1) begin : fa wire t = a[i] ^ b[i]; assign s[i] = t ^ c[i]; assign c[i+1] = (a[i] & b[i]) | (t & c[i]); if (i % 2) always @(posedge clk) p[i] <= t; else always @(negedge clk) p[i] <= ~t; end assign s[8] = c[8]; endmodule

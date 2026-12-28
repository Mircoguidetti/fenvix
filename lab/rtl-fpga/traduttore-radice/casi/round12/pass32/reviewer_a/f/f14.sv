// f14 vector driven partly and default by initial: register part
module t(input clk, input rst, input [7:0] a, output logic [7:0] y); logic [7:0] s = 8'hff; always_ff @(posedge clk) if (rst) s[3:0] <= 0; else s[3:0] <= a; always_ff @(posedge clk) s[7:4] <= s[3:0]; assign y = s; endmodule

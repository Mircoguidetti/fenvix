//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
typedef struct { logic [7:0] d; logic v; } u; u r [4]; always_ff @(posedge clk) if (e) begin r[s[1:0]].d <= a; r[s[1:0]].v <= w; end assign y = r[t[1:0]].d; assign z = r[0].v;
endmodule

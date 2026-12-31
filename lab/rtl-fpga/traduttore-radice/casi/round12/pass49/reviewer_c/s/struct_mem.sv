//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
typedef struct packed { logic [7:0] d; logic v; } u; u r [8]; always_ff @(posedge clk) begin if (e) r[s] <= '{d: a, v: 1'b1}; if (w) r[t].v <= 0; end assign y = r[t].d; assign z = r[s].v;
endmodule

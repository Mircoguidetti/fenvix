module j5(input logic clk, rst, v, input logic [15:0] a, input logic signed [15:0] b, input logic [31:0] c, input logic [3:0] e, output logic [7:0] ox1, output logic [15:0] ox2, output logic [15:0] ox3);
logic rst_n; assign rst_n = ~rst;
logic [7:0] x1m [2][4]; logic x1k; logic [1:0] x1p; logic [7:0] x1;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x1p <= '0; x1k <= 1'b0; end else begin if (v) begin x1p <= x1p + 1'b1; if (&x1p) x1k <= ~x1k; end end
always_ff @(posedge clk) begin if (v) x1m[x1k][x1p] <= 8'(b >> e); x1 <= x1m[!x1k][2'($signed(v))]; end
function automatic logic [15:0] x2f(logic [15:0] s, logic [7:0] d); for (int i=7;i>=0;i--) s = {s[14:0], 1'b0} ^ ({16{s[15] ^ d[i]}} & 16'd6667); return s; endfunction
logic [15:0] x2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x2 <= '1; end else begin if (v) x2 <= x2f(x2, 8'(b >> e)); end
logic [3:0][3:0] x3i, x3q; logic [15:0] x3; assign x3 = x3q; logic [3:0][1:0] x3s; assign x3i = 16'($signed(x1)); assign x3s = 8'($signed(e));
always_comb for (int o=0;o<4;o++) begin x3q[o] = '0; for (int i=0;i<4;i++) if (x3s[o] == i) x3q[o] |= x3i[i]; end
assign ox1 = x1;
assign ox2 = x2;
assign ox3 = x3;
endmodule

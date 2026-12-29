module case_500000097(input logic clk, rst, v, input logic [15:0] a, input logic signed [15:0] b, input logic [31:0] c, input logic [3:0] e, output logic [15:0] ox1, output logic [7:0] ox2, output logic [6:0] ox3, output logic [15:0] ox4);
logic rst_n; assign rst_n = ~rst;
function automatic logic [15:0] x1f(logic [15:0] s, logic [3:0] d); foreach (d[i]) s = {s[14:0], 1'b0} ^ ({16{s[15] ^ d[i]}} & 16'd5159); return s; endfunction
logic [15:0] x1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x1 <= '1; end else begin if (v) x1 <= x1f(x1, 4'($signed(v))); end
logic x2l, x2g; always_latch if (!clk) x2l = a[15-:1] | a[13+:1]; assign x2g = clk & x2l; logic [7:0] x2; always_ff @(posedge x2g) x2 <= x2 + 8'({8{v}});
logic signed [6:0] x3t [1:7]; logic signed [3:0] x3l [4]; for (genvar i=0;i<4;i++) begin assign x3l[i] = x2[0+:4] - 4'(i); assign x3t[4+i] = x3l[i]; end for (genvar i=1;i<4;i++) assign x3t[i] = x3t[2*i] - x3t[2*i+1]; logic signed [6:0] x3; assign x3 = x3t[1];
logic [255:0] x4w; logic [15:0] x4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x4w <= '0; end else begin if (v) x4w <= {x4w[239:0], 16'({16{v}})} ; else if (x3[6-:1]) x4w[3'($signed(v))*16+:16] <= 16'({4{e}}); else x4w <= x4w + 256'(16'(c >> e)); end
assign x4 = x4w[4'(b >> e)*8+:16] ^ x4w[255-:16];
assign ox1 = x1;
assign ox2 = x2;
assign ox3 = x3;
assign ox4 = x4;
endmodule

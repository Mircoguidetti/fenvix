module strm(input logic clk, input logic [63:0] d, input logic [2:0] m, output logic [63:0] a, b, c, output logic [31:0] e, output logic [7:0] o [4]);
 typedef struct packed {logic [7:0] op; logic signed [11:0] im; logic [3:0] r; logic [7:0] z;} i_t; i_t i; typedef union packed {logic [31:0] w; logic [3:0][7:0] b; i_t s;} u_t; u_t u;
 assign i = {<<8{d[31:0]}}; assign u.w = d[63:32] ^ i; always_ff @(posedge clk) begin a <= {<<{d}}; b <= {<<8{d}}; c <= {>>{d[15:0], d[63:16]}}; e <= 32'(i.im) + 32'(u.s.im) * u.b[m[1:0]]; {o[0],o[1],o[2],o[3]} <= {<<8{u}}; end
endmodule

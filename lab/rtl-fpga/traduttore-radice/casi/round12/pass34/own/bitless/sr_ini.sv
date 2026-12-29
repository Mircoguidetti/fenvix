typedef struct {logic [6:0] a; logic v;} st;
module pw(input shortreal i ); shortreal k ; assign k = i; endmodule
module sr_ini(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; shortreal z  = 1.0; pw u(z); endmodule

module c620001195(input clk, rn, e, input [63:0] a, b, output [63:0] oq0, output [63:0] oq1);
 wire [63:0] q0; assign q0 = e ? a : 'z; assign q0 = e ? 'z : a;
 typedef union packed {logic [63:0] v; struct packed {logic t; logic [62:0] r;} f;} Uq1; Uq1 uq1; always_ff @(posedge clk) begin uq1.v <= 64'd2070; if (e) uq1.f.t <= b[0]; end wire [63:0] q1 = uq1.f.r;
 assign oq0 = q0;
 assign oq1 = q1;
endmodule

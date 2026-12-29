// fields of a struct: some registers, some logic
module h2(input clk, rst, input [7:0] a, input v, r, output logic [7:0] q, output logic vo, rdy, output logic [3:0] n);
 typedef struct packed {logic v; logic rdy; logic [7:0] d; logic [3:0] n;} s_t; s_t s, t; assign s.rdy=!s.v|t.rdy; assign t.rdy=!t.v|r; assign s.n=t.n+4'(s.v)+4'(t.v);
 always_ff @(posedge clk) if (rst) begin s.v<=0; t.v<=0; t.n<=0; end else begin if (s.rdy) begin s.v<=v; s.d<=a; end if (t.rdy) begin t.v<=s.v; t.d<=s.d; end if (t.v&r) t.n<=t.n+1; end
 assign rdy=s.rdy; assign q=t.d; assign vo=t.v; assign n=s.n;
endmodule

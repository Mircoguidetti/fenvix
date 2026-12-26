//C clk=4,ck2=2
module f5b(input clk, ck2, input [7:0] d, output logic [7:0] q);
 typedef struct packed {logic a; logic b;} s_t; s_t s; assign s = '{a:ck2, b:1'b0}; always_ff @(posedge clk iff s.a) q <= d;
endmodule

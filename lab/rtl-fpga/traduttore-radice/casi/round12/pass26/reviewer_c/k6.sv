module k6(input clk, en, f, input [7:0] a, output logic [7:0] q, r);
typedef struct packed {logic c; logic e;} s; s x; assign x = '{clk, en};
always @(posedge x.c iff x.e) q <= q + a; always @(negedge x.c iff !x.e) r <= r + a;
endmodule

module o5s(inout wire [7:0] p, input en, input [7:0] d); assign p = en ? d : 'z; endmodule
module o5(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
wire [7:0] bus; o5s u1(bus, a[0], a); o5s u2(bus, ~a[0], b); always_ff @(posedge clk) q <= bus; assign r = bus; assign s = 0;
endmodule

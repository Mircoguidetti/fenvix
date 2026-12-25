module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
struct packed {logic [3:0][7:0] q; logic [31:0] z;} s; always_ff @(posedge clk) begin s.q[b[2:0]] <= a; s.z <= b; end assign o = s.q[b[4:3]]; assign o2 = s.z[7:0];
endmodule

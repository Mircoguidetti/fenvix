//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
task automatic st(input [7:0] x); y <= x; z <= z + 1; endtask always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin y <= 0; z <= 0; end else if (e) st(a); else st(b);
endmodule

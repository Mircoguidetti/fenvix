module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 always_ff @(posedge clk) begin q <= d; r <= e; if (en && we) begin $display("%t %h", $time, d); $write("x"); end end initial begin $dumpfile("x.vcd"); $dumpvars; end final $display("end");
endmodule

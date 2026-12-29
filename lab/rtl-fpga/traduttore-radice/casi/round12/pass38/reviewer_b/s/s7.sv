module s7(input clk, input [1023:0] d, input [6:0] be, input [127:0] m, output logic [1023:0] q);
 always_ff @(posedge clk) begin automatic int p = be; for (int i = 0; i < 128; i++) if (m[i]) begin q[8*p +: 8] <= d[8*i +: 8]; p = (p + 1) % 128; end end
endmodule
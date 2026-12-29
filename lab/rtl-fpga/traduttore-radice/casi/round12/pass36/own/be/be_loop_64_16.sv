module be_loop_64_16(input logic clk, input logic we, re, input logic [5:0] ra, wa, input logic [15:0] be, input logic [127:0] d, output logic [127:0] q);
 logic [127:0] m [64]; always_ff @(posedge clk) begin if (we) for (int i=0;i<16;i++) if (be[i]) m[wa][i*8+:8] <= d[i*8+:8]; end always_ff @(posedge clk) if (re) q <= m[ra];
endmodule

module c05(input logic clk, rst_n, input logic [3:0] d, output logic [3:0] q, cnt, output logic tc); always_ff @(posedge clk or negedge rst_n) if (!rst_n) cnt <= 0; else cnt <= cnt + 1; assign tc = cnt == 4'hf; always_ff @(posedge tc or negedge rst_n) if (!rst_n) q <= 0; else q <= q + d;
endmodule

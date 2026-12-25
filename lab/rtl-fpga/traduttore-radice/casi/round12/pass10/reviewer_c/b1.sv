module b1(input clk, input [15:0] n, input [7:0] mem_i, output logic [15:0] y, output [15:0] z, output [7:0] w);
 const int unsigned K = 4;
 logic [7:0] mem [8];
 always_ff @(posedge clk) mem[n[2:0]] <= mem_i;
 always_ff @(posedge clk) y <= n / $size(mem);
 assign z = n / 16'(K);
 assign w = mem[mem_i[2:0]];
endmodule

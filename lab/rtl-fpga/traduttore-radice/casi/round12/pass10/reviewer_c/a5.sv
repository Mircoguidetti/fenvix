module a5(input clk, input [15:0] n, input [7:0] mem_i, output logic [15:0] y, output [15:0] z, output [7:0] w);
 logic [7:0] mem [8];
 wire [15:0] step = 16'd4;
 always_ff @(posedge clk) mem[n[2:0]] <= mem_i;
 always_ff @(posedge clk) y <= n / $size(mem);
 assign z = n / step;
 assign w = mem[mem_i[2:0]];
endmodule

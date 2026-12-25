for N in (1000,2000,4000):
    open(f"/tmp/rev_g13_a/findings/perf/reg{N}.sv","w").write(f"""// {N} copies of a register with an enable, one after the other
module reg{N}_u(input clk, en, input [7:0] d, output reg [7:0] q); always @(posedge clk) if (en) q <= d; endmodule
module reg{N}(input clk, en, input [7:0] d, output [7:0] y); wire [7:0] c [0:{N}]; assign c[0] = d; assign y = c[{N}];
  genvar g; generate for (g = 0; g < {N}; g = g + 1) begin : l reg{N}_u u(clk, en, c[g], c[g+1]); end endgenerate
endmodule
""")

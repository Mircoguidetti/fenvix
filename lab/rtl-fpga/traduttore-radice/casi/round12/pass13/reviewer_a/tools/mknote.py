for N in (250,500,1000,2000):
    open(f"/tmp/rev_g13_a/findings/perf/sg{N}.sv","w").write(f"""// {N} units with a calculation that the C++ of Verilator gets wrong
module sg{N}_u(input clk, input [7:0] d, input [2:0] s, output reg [31:0] q); always @(posedge clk) q <= (~{{31'd0, d != q[7:0]}}) >> s; endmodule
module sg{N}(input clk, input [7:0] d, input [2:0] s, output [31:0] y); wire [31:0] c [0:{N}]; assign c[0] = d; assign y = c[{N}];
  genvar g; generate for (g = 0; g < {N}; g = g + 1) begin : l sg{N}_u u(clk, c[g][7:0], s, c[g+1]); end endgenerate
endmodule
""")

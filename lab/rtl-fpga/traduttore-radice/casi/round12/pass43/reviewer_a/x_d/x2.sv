module x2(input clk, input [31:0] a, b, output logic [31:0] y); // fp32 mul, flush denormals
 wire sa=a[31], sb=b[31]; wire [7:0] ea=a[30:23], eb=b[30:23]; wire [47:0] p = {ea!=0,a[22:0]} * {eb!=0,b[22:0]}; logic signed [9:0] e; logic [23:0] m; logic g, st;
 always_comb begin e = $signed({2'b0,ea}) + $signed({2'b0,eb}) - 10'sd127 + 10'(p[47]); {m,g} = p[47] ? {p[47:24], p[23]} : {p[46:23], p[22]}; st = p[47] ? |p[22:0] : |p[21:0]; if (g & (st | m[0])) begin {g, m} = {1'b0, m} + 25'd1; if (g) begin m = 24'h800000; e++; end end end
 always_ff @(posedge clk) if (&ea | &eb) y <= {sa^sb, 8'hff, 23'(|a[22:0] | |b[22:0])}; else if (e <= 0 || ea==0 || eb==0) y <= {sa^sb, 31'd0}; else if (e >= 255) y <= {sa^sb, 8'hff, 23'd0}; else y <= {sa^sb, e[7:0], m[22:0]}; endmodule

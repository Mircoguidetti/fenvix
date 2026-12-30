`define ADD(a, b=1) ((a) + (b))
`define NM(x) sig_``x
`define STR(x) `"x`"
module t #(parameter string MODE = "FAST", parameter int L [3] = '{1, 2, 4}, parameter logic [3:0][7:0] PK = {8'd9, 8'd7, 8'd5, 8'd3}) (input clk, input [7:0] a, output logic [7:0] q, output logic [7:0] y);
logic [7:0] `NM(x), `NM(y); assign `NM(x) = `ADD(a), `NM(y) = `ADD(a, 3);
generate if (MODE == "FAST") begin : f always_ff @(posedge clk) q <= `NM(x) + L[a[1:0] % 3]; end else begin : s always_ff @(posedge clk) q <= `NM(y); end endgenerate
localparam int SUM = L.sum(); assign y = PK[a[1:0]] ^ `NM(y) + 8'($bits(L)) + 8'(L[2] ** 2);
endmodule

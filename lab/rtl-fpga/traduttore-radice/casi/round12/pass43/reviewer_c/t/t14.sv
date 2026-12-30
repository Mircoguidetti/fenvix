module t14(input clk, rst, input [7:0] i, output logic [7:0] m); // median/minmax regs with functions with output args and nested calls
 logic [7:0] w [5]; function automatic logic [7:0] mx(logic [7:0] a, b); return a > b ? a : b; endfunction function automatic logic [7:0] mn(logic [7:0] a, b); return a < b ? a : b; endfunction function automatic logic [7:0] med3(logic [7:0] a, b, c); return mx(mn(a,b), mn(mx(a,b), c)); endfunction
 always_ff @(posedge clk) if (rst) w <= '{5{8'h0}}; else begin w <= '{i, w[0], w[1], w[2], w[3]}; m <= med3(med3(w[0],w[1],w[2]), w[3], w[4]); end endmodule

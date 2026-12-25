module t(input [7:0] a, output logic [7:0] y); function automatic int clog(input int v); clog = 0; while ((1<<clog) < v) clog++; endfunction localparam W = clog(8); assign y = a[W-1:0] + W; endmodule

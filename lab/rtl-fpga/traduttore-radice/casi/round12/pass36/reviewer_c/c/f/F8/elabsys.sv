module t #(parameter N=8)(input logic [N-1:0] a, output logic y); if (N < 2) $error("N"); initial begin assert (N % 2 == 0) else $fatal(1, "odd"); $info("N=%0d", N); end assign y = ^a; endmodule

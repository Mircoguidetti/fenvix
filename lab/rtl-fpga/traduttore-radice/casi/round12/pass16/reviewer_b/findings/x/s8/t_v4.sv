module t_v4(input en, d, output logic q); wire e = ~en; always @(e) if (e) q = d; endmodule //S en=1,d=1;en=0;d=0;en=1;en=0 //O q //W 0 1 1 1 0

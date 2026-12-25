module t_k3(input [7:0] a, output logic [3:0] h, l, output logic [7:0] r); always_comb begin {>>{h, l}} = a; {<<{r}} = a; end endmodule //S a=33 //O h,l,r //W 2 1 84

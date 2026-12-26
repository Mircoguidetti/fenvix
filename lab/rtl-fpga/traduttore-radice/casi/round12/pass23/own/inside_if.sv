module t(input signed [15:0] a, output logic o, p); 
always_comb if (a inside {[-4:4]}) o = 1; else o = 0;
assign p = a inside {[-4:4]};
endmodule

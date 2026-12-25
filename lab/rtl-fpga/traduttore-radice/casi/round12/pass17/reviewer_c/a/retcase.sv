module t(input signed [3:0] s, input [1:0] m, output logic [7:0] o);
 typedef enum logic signed [2:0] {A=-1,B=0,C=2} e; e x; assign x = e'(s[2:0]);
 always_comb unique case (x) A: o = 1; B: o = 2; 3'd2: o = 3; default: o = 4; endcase
endmodule

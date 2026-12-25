module t(input clk, en, d, output logic q, qn); wire a,b; nand(a,d,en),(b,a,en); logic s; always_latch if (en) s<=d; assign q=s,qn=~s^a^b; endmodule

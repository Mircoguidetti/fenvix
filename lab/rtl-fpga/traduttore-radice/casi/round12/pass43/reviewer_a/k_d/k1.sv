module k1(input signed [15:0] x, output logic signed [39:0] y); localparam logic signed [3:0][3:0] C = 16'hf123; localparam [3:0] D = C[1]; assign y = 40'(C) + 40'(D); endmodule

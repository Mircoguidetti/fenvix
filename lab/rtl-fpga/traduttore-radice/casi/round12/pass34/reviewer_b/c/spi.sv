module t(input logic sck, csn, mosi, clk, rst_n, input logic [7:0] tx, output logic miso, output logic [7:0] rx, output logic rdy);
 logic [2:0] bc; logic [6:0] sh; logic [7:0] hold, tsh; logic tg; logic [2:0] s;
 always_ff @(posedge sck or posedge csn) if (csn) bc <= 0; else begin bc <= bc + 1; sh <= {sh[5:0], mosi}; if (bc == 7) begin hold <= {sh, mosi}; tg <= ~tg; end end
 always_ff @(negedge sck or posedge csn) if (csn) tsh <= tx; else tsh <= {tsh[6:0], 1'b1}; assign miso = csn ? 1'b0 : tsh[7];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s <= 0; rdy <= 0; end else begin s <= {s[1:0], tg}; rdy <= s[2] ^ s[1]; if (s[2]^s[1]) rx <= hold; end
endmodule

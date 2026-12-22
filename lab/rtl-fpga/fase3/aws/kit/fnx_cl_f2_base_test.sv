// Fase 3, P10: test della CL con il banco di prova del kit AWS (docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md §5).
// Rigioca la traccia di kit/fai_traccia.py (chiamate dell'host registrate nel banco di P9) con le funzioni del modello
// della shell di AWS (sh_dpi_tasks.svh, aws-fpga c0671419) e confronta ogni lettura con quella registrata.
// Il nome del modulo è quello che il Makefile.tests della cartella fatta da create_new_cl.py si aspetta.
// Avanzamento ed esito vanno in un file nostro (FNX_AVANZAMENTO), scritto con $fflush: la macchina legge quello,
// perché l'uscita di xsim passa da una pipe del kit che, se XSIM viene fermato, perde le ultime righe.
`include "common_base_test.svh"

`ifndef FNX_TRACCIA
 `define FNX_TRACCIA "/root/fnx/traccia.txt"
`endif
`ifndef FNX_AVANZAMENTO
 `define FNX_AVANZAMENTO "/root/fnx/avanzamento.txt"
`endif
`ifndef FNX_SH
 `define FNX_SH tb.card.fpga.sh
`endif

module fnx_cl_f2_base_test();
   import tb_type_defines_pkg::*;

   localparam logic [63:0] HM = 64'h0000_0001_0000_0000;   // buffer nella memoria host del banco
   localparam int MAX_ERRORI_SCRITTI = 20;
   localparam int MAX_ATTESA = 200000;                       // letture per un P (circa 200000 accessi OCL)
   localparam int MAX_DMA_10NS = 100000;                     // 1 ms simulato per un DMA (8 KB vanno in circa 5 us)

   int fd, fa;
   int n_ops, fatte, errori, scritti, prossimo;
   bit fermo;
   // nel modello della shell ogni poke_pcis_wc toglie 1 al contatore del DMA del canale 0 (sh_bfm.sv r. 702-705) senza
   // averlo alzato: un DMA verso la CL dopo una scrittura BAR4 non risulterebbe mai finito. La traccia di fai_traccia.py
   // non lo fa (BAR4 solo alla fine); se una traccia lo fa, il test lo dice invece di aspettare
   bit dopo_bw = 0;

   // transazioni di scrittura PCIS inviate e risposte B arrivate: dopo ogni DMA si aspetta che siano pari e si
   // toglie la coda delle risposte del modello della shell, che il DMA non svuota (sh_bfm.sv r. 721-730)
   int unsigned n_aw = 0, n_b = 0;
   always @(posedge `FNX_SH.clk_core) begin
      if (`FNX_SH.sh_cl_dma_pcis_awvalid && `FNX_SH.cl_sh_dma_pcis_awready) n_aw++;
      if (`FNX_SH.cl_sh_dma_pcis_bvalid && `FNX_SH.sh_cl_dma_pcis_bready) n_b++;
   end

   task automatic sbaglio(input string cosa);
      errori++;
      error_count++;
      if (scritti < MAX_ERRORI_SCRITTI) begin
         scritti++;
         $display("[%t] FNXK ERRORE op %0d: %s", $realtime, fatte, cosa);
         $fdisplay(fa, "ERRORE|op=%0d|%s", fatte, cosa);
         $fflush(fa);
      end
   endtask

   task automatic svuota_b();
      int t;
      t = 0;
      while (n_b != n_aw && t < MAX_DMA_10NS) begin
         #10ns;
         t++;
      end
      if (n_b != n_aw) sbaglio($sformatf("risposte B mancanti: %0d transazioni, %0d risposte", n_aw, n_b));
      foreach (`FNX_SH.cl_sh_b_resps[i])
         if (`FNX_SH.cl_sh_b_resps[i].resp != 2'b00)
            sbaglio($sformatf("risposta B non OKAY: %0d", `FNX_SH.cl_sh_b_resps[i].resp));
      `FNX_SH.cl_sh_b_resps.delete();
   endtask

   // legge n parole da 64 bit nel formato "Z k" / "V k w1 .. wk" della traccia
   task automatic leggi_parole(input int n, ref logic [63:0] w[]);
      string t;
      int k, i, r;
      logic [63:0] x;
      w = new[n];
      i = 0;
      while (i < n) begin
         r = $fscanf(fd, "%s %h", t, k);
         if (r != 2 || k <= 0 || i + k > n) begin
            sbaglio($sformatf("traccia malformata (dati, letto '%s' %0d)", t, k));
            fermo = 1;
            return;
         end
         if (t == "Z") begin
            for (int j = 0; j < k; j++) w[i + j] = 64'h0;
         end else if (t == "V") begin
            for (int j = 0; j < k; j++) begin
               r = $fscanf(fd, "%h", x);
               if (r != 1) begin sbaglio("traccia malformata (parola)"); fermo = 1; return; end
               w[i + j] = x;
            end
         end else begin
            sbaglio($sformatf("traccia malformata (atteso Z o V, letto '%s')", t));
            fermo = 1;
            return;
         end
         i += k;
      end
   endtask

   task automatic dma_scrivi(input logic [63:0] byte_a, input logic [63:0] w[]);
      int t;
      for (int i = 0; i < w.size(); i++)
         for (int b = 0; b < 8; b++) tb.hm_put_byte(.addr(HM + 8 * i + b), .d(w[i][8 * b +: 8]));
      tb.que_buffer_to_cl(.chan(0), .src_addr(HM), .cl_addr(byte_a), .len(8 * w.size()));
      tb.start_que_to_cl(.chan(0));
      t = 0;
      while (!tb.is_dma_to_cl_done(.chan(0)) && t < MAX_DMA_10NS) begin
         #10ns;
         t++;
      end
      if (!tb.is_dma_to_cl_done(.chan(0))) begin
         sbaglio($sformatf("DMA verso la CL a %h non finito", byte_a));
         fermo = 1;
         return;
      end
      svuota_b();
   endtask

   task automatic dma_leggi(input logic [63:0] byte_a, input logic [63:0] w[]);
      int t;
      logic [63:0] x;
      for (int i = 0; i < 8 * w.size(); i++) tb.hm_put_byte(.addr(HM + i), .d(8'hA5));   // niente dati vecchi
      tb.que_cl_to_buffer(.chan(0), .dst_addr(HM), .cl_addr(byte_a), .len(8 * w.size()));
      tb.start_que_to_buffer(.chan(0));
      t = 0;
      while (!tb.is_dma_to_buffer_done(.chan(0)) && t < MAX_DMA_10NS) begin
         #10ns;
         t++;
      end
      if (!tb.is_dma_to_buffer_done(.chan(0))) begin
         sbaglio($sformatf("DMA dalla CL a %h non finito", byte_a));
         fermo = 1;
         return;
      end
      #100ns;   // l'ultima battuta va in memoria host nello stesso fronte che dà il DMA per finito
      for (int i = 0; i < w.size(); i++) begin
         for (int b = 0; b < 8; b++) x[8 * b +: 8] = tb.hm_get_byte(.addr(HM + 8 * i + b));
         if (x !== w[i]) sbaglio($sformatf("DMA a %h, parola %0d: %h invece di %h", byte_a, i, x, w[i]));
      end
   endtask

   task automatic bar4_scrivi(input logic [63:0] byte_a, input logic [63:0] w[]);
      logic [31:0] dw[$];
      svuota_b();
      for (int i = 0; i < w.size(); i++) begin
         dw.push_back(w[i][31:0]);
         dw.push_back(w[i][63:32]);
      end
      tb.poke_pcis_wc(.addr(byte_a), .data(dw));
      svuota_b();
   endtask

   initial begin
      string k;
      logic [63:0] a, v, x;
      logic [511:0] riga;
      logic [63:0] w[];
      int r, n, cicli;

      fermo = 0; errori = 0; scritti = 0; fatte = 0;
      fa = $fopen(`FNX_AVANZAMENTO, "w");
      fd = $fopen(`FNX_TRACCIA, "r");
      if (fd == 0) begin
         $fdisplay(fa, "FINE|errori=1|ops=0|traccia non aperta");
         $fclose(fa);
         $fatal(1, "FNXK traccia non aperta: %s", `FNX_TRACCIA);
      end
      r = $fscanf(fd, "%s %d %d", k, n, n_ops);
      if (r != 3 || k != "FNXTRACCIA" || n != 1) begin
         $fdisplay(fa, "FINE|errori=1|ops=0|intestazione della traccia sbagliata");
         $fclose(fa);
         $fatal(1, "FNXK intestazione della traccia sbagliata");
      end
      $fdisplay(fa, "INIZIO|ops=%0d|t=%0t", n_ops, $realtime);
      $fflush(fa);

      tb.power_up(.clk_recipe_a(ClockRecipe::A0));
      prossimo = n_ops / 20;

      while (!fermo) begin
         r = $fscanf(fd, "%s", k);
         if (r != 1) begin sbaglio("traccia finita senza E"); break; end
         if (k == "E") break;
         case (k)
            "W", "R", "P", "BR": begin
               r = $fscanf(fd, "%h %h", a, v);
               if (r != 2) begin sbaglio($sformatf("traccia malformata (%s)", k)); break; end
               if (k == "W") tb.poke_ocl(.addr(a), .data(v[31:0]));
               else if (k == "R") begin
                  tb.peek_ocl(.addr(a), .data(x));
                  if (x[31:0] !== v[31:0]) sbaglio($sformatf("OCL %h: %h invece di %h", a, x[31:0], v[31:0]));
               end else if (k == "P") begin
                  cicli = 0;
                  do begin
                     tb.peek_ocl(.addr(a), .data(x));
                     cicli++;
                  end while (x[31:0] !== v[31:0] && cicli < MAX_ATTESA);
                  if (x[31:0] !== v[31:0]) begin
                     sbaglio($sformatf("attesa su OCL %h: %h invece di %h dopo %0d letture", a, x[31:0], v[31:0],
                                       cicli));
                     fermo = 1;
                  end
               end else begin   // BR: lettura da 32 bit con BAR4 = una battuta PCIS, si prende la parola giusta
                  svuota_b();
                  tb.peek_pcis(.addr({a[63:6], 6'h0}), .data(riga));
                  if (riga[32 * a[5:2] +: 32] !== v[31:0])
                     sbaglio($sformatf("BAR4 %h: %h invece di %h", a, riga[32 * a[5:2] +: 32], v[31:0]));
               end
            end
            "DW", "DR", "BW": begin
               r = $fscanf(fd, "%h %h", a, v);
               if (r != 2) begin sbaglio($sformatf("traccia malformata (%s)", k)); break; end
               leggi_parole(int'(v), w);
               if (fermo) break;
               if (k == "DW" && dopo_bw) begin
                  sbaglio("DMA verso la CL dopo una scrittura BAR4: il modello della shell non lo dà mai per finito");
                  fermo = 1;
               end else if (k == "DW") dma_scrivi(a, w);
               else if (k == "DR") dma_leggi(a, w);
               else begin bar4_scrivi(a, w); dopo_bw = 1; end
            end
            default: begin
               sbaglio($sformatf("operazione sconosciuta '%s'", k));
               fermo = 1;
            end
         endcase
         fatte++;
         if (fatte >= prossimo) begin
            $fdisplay(fa, "AVANZAMENTO|ops=%0d/%0d|errori=%0d|t=%0t", fatte, n_ops, errori, $realtime);
            $fflush(fa);
            prossimo += n_ops / 20 > 0 ? n_ops / 20 : 1;
         end
      end

      if (!fermo && fatte != n_ops) sbaglio($sformatf("operazioni fatte %0d invece di %0d", fatte, n_ops));
      if (tb.chk_prot_err_stat()) sbaglio("controllore del protocollo AXI del kit: violazioni");
      $fdisplay(fa, "FINE|errori=%0d|ops=%0d/%0d|protocollo=%0d|t=%0t", errori, fatte, n_ops, tb.chk_prot_err_stat(),
                $realtime);
      $fflush(fa);
      $fclose(fa);
      $fclose(fd);
      tb.power_down();
      report_pass_fail_status();
      $finish;
   end
endmodule

Attribute VB_Name = "utils"
Option Explicit

' ===========================================================================
' DOKUMENTASI API WINDOWS (KERNEL32)
' ===========================================================================
' OpenProcess: Membuka akses komunikasi ke proses 3dconverter.exe
Public Declare Function OpenProcess Lib "kernel32" (ByVal dwDesiredAccess As Long, ByVal bInheritHandle As Long, ByVal dwProcessId As Long) As Long

' WriteProcessMemory: Menyuntikkan/Menulis byte baru ke alamat memori (RAM) target
Public Declare Function WriteProcessMemory Lib "kernel32" (ByVal hProcess As Long, ByVal lpBaseAddress As Any, lpBuffer As Any, ByVal nSize As Long, lpNumberOfBytesWritten As Long) As Long

' VirtualProtectEx: Mengubah atribut proteksi memori agar bisa ditulis (Read/Write)
Public Declare Function VirtualProtectEx Lib "kernel32" (ByVal hProcess As Long, ByVal lpAddress As Any, ByVal dwSize As Long, ByVal flNewProtect As Long, lpflOldProtect As Long) As Long

' CloseHandle: Menutup jalur akses setelah proses injeksi selesai
Public Declare Function CloseHandle Lib "kernel32" (ByVal hObject As Long) As Long

' --- Constants untuk Akses Memori ---
Public Const PROCESS_ALL_ACCESS As Long = &H1F0FFF     ' Akses penuh ke proses
Public Const PAGE_EXECUTE_READWRITE As Long = &H40     ' Mode Read, Write, dan Execute

Public Sub LaunchAndPatch()
    Dim TargetEXE As String
    Dim ProcessID As Long
    Dim hProcess As Long
    Dim OldProtect As Long
    
    ' 1. PENENTUAN TARGET
    ' Menunjuk ke file exe yang harus berada di folder yang sama dengan loader
    TargetEXE = App.Path & "\3dconverter.exe"
    
    ' 2. EKSEKUSI APLIKASI
    ' Jalankan aplikasi target. ProcessID akan digunakan sebagai ID unik di RAM
    On Error Resume Next
    ProcessID = Shell(TargetEXE, vbNormalFocus)
    
    ' Validasi jika file tidak ditemukan
    If ProcessID = 0 Then
        MsgBox "Error: File 3dconverter.exe tidak ditemukan di folder yang sama!", vbCritical, "Loader Error"
        Exit Sub
    End If
    
    ' 3. SINKRONISASI (DELAY)
    ' Memberi jeda 0.5 detik agar modul aplikasi termuat sempurna sebelum di-patch
    Dim t As Single: t = Timer
    Do While Timer < t + 0.5: DoEvents: Loop
    
    ' 4. MEMBUKA AKSES PROSES
    hProcess = OpenProcess(PROCESS_ALL_ACCESS, False, ProcessID)
    
    If hProcess <> 0 Then
        ' -------------------------------------------------------------------
        ' PATCH A: FORCE LICENSE SUCCESS (OFFSET 0x409B04)
        ' -------------------------------------------------------------------
        ' Logika: Mengganti awal fungsi pembanding agar selalu mengembalikan nilai 1 (True)
        ' Assembly: MOV EAX, 1; RET (Opcode: B8 01 00 00 00 C3)
        Dim PatchSuccess(5) As Byte
        PatchSuccess(0) = &HB8: PatchSuccess(1) = &H1: PatchSuccess(2) = &H0
        PatchSuccess(3) = &H0: PatchSuccess(4) = &H0: PatchSuccess(5) = &HC3
        
        ' Buka proteksi memori, tulis data, lalu tutup akses
        VirtualProtectEx hProcess, &H409B04, 6, PAGE_EXECUTE_READWRITE, OldProtect
        WriteProcessMemory hProcess, &H409B04, PatchSuccess(0), 6, 0
        
        ' -------------------------------------------------------------------
        ' PATCH B: FORCE REGISTERED FLAG (OFFSET 0x1358071)
        ' -------------------------------------------------------------------
        ' Logika: Menimpa variabel status registrasi secara langsung menjadi 1 (Registered)
        Dim RegFlag As Byte: RegFlag = 1
        
        VirtualProtectEx hProcess, &H1358071, 1, PAGE_EXECUTE_READWRITE, OldProtect
        WriteProcessMemory hProcess, &H1358071, RegFlag, 1, 0
        
        ' 5. MEMBERSIHKAN JEJAK
        CloseHandle hProcess
        
    Else
        MsgBox "Gagal mendapatkan akses ke memori aplikasi!", vbExclamation, "Injection Failed"
    End If
End Sub

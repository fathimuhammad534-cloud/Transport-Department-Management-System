using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Security.Cryptography;
using System.Text;

namespace FinalAssignmentWAD.Models
{
    public static class DbHelper
    {
        public static string GetConnectionString()
        {
            var settings = ConfigurationManager.ConnectionStrings["TDMSConnection"];
            if (settings == null || string.IsNullOrWhiteSpace(settings.ConnectionString))
            {
                throw new InvalidOperationException("Connection string 'TDMSConnection' is missing in Web.config.");
            }
            return settings.ConnectionString;
        }

        public static SqlConnection CreateConnection()
        {
            return new SqlConnection(GetConnectionString());
        }

        // Padan dengan formula SQL: CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', CAST(Salt + Password AS VARCHAR(200))), 2)
        public static string ComputePasswordHash(string salt, string password)
        {
            using (SHA256 sha = SHA256.Create())
            {
                byte[] inputBytes = Encoding.UTF8.GetBytes((salt ?? string.Empty) + (password ?? string.Empty));
                byte[] hashBytes = sha.ComputeHash(inputBytes);

                StringBuilder sb = new StringBuilder(64);
                foreach (byte b in hashBytes)
                {
                    sb.Append(b.ToString("X2")); // Huruf besar hex
                }
                return sb.ToString();
            }
        }

        public static bool VerifyPassword(string salt, string password, string storedHash)
        {
            if (string.IsNullOrWhiteSpace(salt) || password == null || string.IsNullOrWhiteSpace(storedHash))
                return false;

            string computed = ComputePasswordHash(salt, password);
            string expected = storedHash.Trim().ToUpperInvariant();

            if (computed.Length != expected.Length)
                return false;

            int diff = 0;
            for (int i = 0; i < computed.Length; i++)
            {
                diff |= computed[i] ^ expected[i];
            }
            return diff == 0;
        }

        // Sedia dipakai nanti untuk fungsi Sign Up / Daftar Pengguna Baru (32 aksara hex)
        public static string GenerateSalt()
        {
            byte[] saltBytes = new byte[16];
            using (var rng = new RNGCryptoServiceProvider())
            {
                rng.GetBytes(saltBytes);
            }

            StringBuilder sb = new StringBuilder(32);
            foreach (byte b in saltBytes)
            {
                sb.Append(b.ToString("x2"));
            }
            return sb.ToString();
        }
    }
}
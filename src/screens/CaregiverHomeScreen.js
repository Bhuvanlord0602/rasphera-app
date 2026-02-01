import React from 'react';
import { View, Text, TouchableOpacity, StyleSheet } from 'react-native';
import { useAuth } from '../context/AuthContext';

export const CaregiverHomeScreen = () => {
  const { user, logout } = useAuth();

  return (
    <View style={styles.container}>
      <Text style={styles.title}>Caregiver Dashboard</Text>
      <Text style={styles.subtitle}>Welcome, {user?.email}</Text>

      <View style={styles.content}>
        <View style={styles.card}>
          <Text style={styles.cardTitle}>Patient List</Text>
          <Text style={styles.cardDescription}>View and manage assigned patients</Text>
        </View>

        <View style={styles.card}>
          <Text style={styles.cardTitle}>Log Health Data</Text>
          <Text style={styles.cardDescription}>Record patient vitals and observations</Text>
        </View>

        <View style={styles.card}>
          <Text style={styles.cardTitle}>View Schedules</Text>
          <Text style={styles.cardDescription}>Check care appointments and tasks</Text>
        </View>

        <View style={styles.card}>
          <Text style={styles.cardTitle}>Messages</Text>
          <Text style={styles.cardDescription}>Communicate with family members</Text>
        </View>
      </View>

      <TouchableOpacity style={styles.logoutButton} onPress={logout}>
        <Text style={styles.logoutText}>Logout</Text>
      </TouchableOpacity>
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f5f5f5',
    padding: 20
  },
  title: {
    fontSize: 24,
    fontWeight: 'bold',
    marginBottom: 5,
    color: '#333'
  },
  subtitle: {
    fontSize: 14,
    color: '#666',
    marginBottom: 30
  },
  content: {
    flex: 1
  },
  card: {
    backgroundColor: '#fff',
    padding: 20,
    marginBottom: 15,
    borderRadius: 10,
    shadowColor: '#000',
    shadowOpacity: 0.1,
    shadowRadius: 5,
    elevation: 3
  },
  cardTitle: {
    fontSize: 16,
    fontWeight: 'bold',
    color: '#333',
    marginBottom: 5
  },
  cardDescription: {
    fontSize: 14,
    color: '#666'
  },
  logoutButton: {
    backgroundColor: '#FF3B30',
    padding: 15,
    borderRadius: 8,
    alignItems: 'center'
  },
  logoutText: {
    color: '#fff',
    fontSize: 16,
    fontWeight: 'bold'
  }
});
